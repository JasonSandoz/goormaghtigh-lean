# Sage/Magma availability — routes for Coleman (odd p) + Jacobian arithmetic

Date: 2026-12-19. Swarm agent 1 of 10, disjoint scope: this file
only. No Lean run, no git, no install performed. Uncommitted until
both walls finished (Jason). Context: `STATUS.md`,
`drafts/coleman_c7_data_spec.md` (p = 2 outside Sage/BBK; p = 3
fallback redesign, §8 there).

## 0. Headline

- **apt route is dead on this machine.** Ubuntu 24.04.5 LTS x86_64;
  `apt-cache policy sagemath` → Installed: (none), Candidate:
  (none). No `sage`, `magma`, `julia`, `conda`, `micromamba`,
  `docker`, `podman`, or `nix` on PATH. Only CAS present: PARI/gp
  (`/usr/bin/gp`, 2.15.4 per STATUS).
- **Conda-forge route is feasible and is the recommendation.**
  Machine: 4 CPUs, 7.8 GiB RAM (3.2 GiB available at probe time),
  146 G free on home. Sage via Miniforge/conda-forge is the
  upstream-recommended route when the distro package is absent or
  stale; expected download order 1–2 GB, well inside disk budget.
  RAM is the binding constraint for the computation, not the
  install: run Sage heavy jobs serialized like Lean checks and
  CAS jobs (agents.md memory rule), never beside a Lean check.
- **Magma is not installable here without a licence.** It is
  proprietary, distributed by subscription/institutional agreement;
  downloads currently restricted to existing subscribers. Routes:
  Jason/institutional licence, or the free limited online
  calculator for small cross-checks only (not genus-6 Coleman at
  precision, and provenance/version control would be weak).
- **What Sage buys us:** Coleman integrals at odd primes of good
  reduction (the p = 3 fallback and cross-prime sanity check),
  hyperelliptic Jacobian Mumford arithmetic over Q and finite
  fields, point counts. **What it does not buy:** p = 2 Coleman
  (BBK algorithm is p > 2), rank/Selmer for genus ≥ 2 Jacobians
  (that stays Wall 1 / PARI), or a Mordell–Weil basis.

## 1. Machine probe (this session, read-only)

```
PRETTY_NAME="Ubuntu 24.04.5 LTS", x86_64, 4 CPUs
Mem: 7.8 GiB total, 3.2 GiB available at probe
/home: 150 G total, 146 G free
which sage magma julia conda micromamba docker podman nix -> (none)
which gp -> /usr/bin/gp
apt-cache policy sagemath -> Installed: (none), Candidate: (none)
```

Caveat: apt candidate absence is w.r.t. the currently configured
repositories; no `apt-get update` was run (install-adjacent, out of
scope). Even if a universe package appeared, upstream warns not to
install Sage older than 9.5 and recommends conda where distro
packages are not up to date — so the conclusion is unchanged.

## 2. Sage install routes, ranked

1. **Miniforge + conda-forge (recommended).** Upstream installation
   guide: on Linux, `conda create -n sage sage python=3.13` (or
   `mamba create -n sage sage`), then `conda activate sage; sage`.
   x86_64 Linux is supported. Size evidence is indirect: one
   course README reports ~350 packages / ~1 GB installed; a PyPI
   package requiring a Sage conda env reports ~2 GB to download,
   5–15 minutes. Budget: assume 2–5 GB on disk with package cache,
   tens of minutes wall time on this network (unknown; PARI apt
   install took ~2.5 min but is far smaller). Isolated env: does
   not touch system Python, Lean, or PARI. Pin and record exact
   Sage version + env export at install time (provenance rule).
2. **AppImage (3-manifolds project).** Self-contained binary
   mentioned in the upstream guide; caveat: no Cython, so building
   certain programs/installing optional packages is impossible.
   Acceptable fallback if conda solving fails; version pinning is
   by filename/hash, record both.
3. **Docker image.** Upstream lists SageMath Docker images, but no
   docker/podman on this machine; installing a container runtime
   to get Sage is strictly more invasive than conda. Skip.
4. **Nix.** `nix-env -iA nixpkgs.sage` upstream; nix absent, and a
   nix store is a large second package universe. Skip.
5. **Source build.** No: hours of CPU on 4 cores / 7.8 GiB,
   competing with Lean checks and CAS; binary routes exist.
6. **Cloud (Binder / CoCalc-style).** Upstream guide links a Sage
   Binder repo for JupyterLab. Zero install, but: session limits,
   no guarantee of version, data leaves the machine, exports must
   be pulled back with provenance. Fine for a 10-minute API probe
   (does `coleman_integrals_on_basis` accept our model shape?),
   not for production data. Any use needs Jason approval as an
   external send of curve data (curve equations are not secret,
   but the rule is the rule).

## 3. Coleman at odd p: what Sage actually provides

- Sage implements Coleman integrals for hyperelliptic curves over
  p-adic fields (`HyperellipticCurve_padic_field`,
  `coleman_integral`, `coleman_integrals_on_basis`-style basis
  integrals; Monsky–Washnitzer cohomology underneath), per current
  docs. The underlying Balakrishnan–Bradshaw–Kedlaya algorithm is
  for hyperelliptic curves of good reduction at **p > 2**. So:
  p = 3 fallback (§8 of the C7 spec) is tool-supported; p = 2
  Exact-3 data is not, and must not be planned around Sage.
- Fit to our curves: C7/C13/C19 have odd-degree models
  `X^2 = 4f+1` (deg 13/25/37, genus 6/12/18). Genus-3
  Chabauty–Coleman experiments in Sage are published; genus 6 at
  p = 3, modest precision (spec wants rows mod `3^prec`, prec
  analogous to 24 bits ≈ 3^15) is a plausible first run but
  **unbenchmarked** — Frobenius matrix is 2g×2g, so C13 (24×24)
  and C19 (36×36) over Z/3^prec are the scaling risk, in RAM as
  much as time. Gate: C7 p = 3 at low precision first, measure
  time/RSS, extrapolate before promising C13/C19.
- Precision honesty: Sage p-adic output carries precision bounds
  in the p-adic field arithmetic, but whether the Coleman
  implementation's returned precision is proved or heuristic for
  our genus/prime must be recorded from the installed version's
  docs/source at run time, not assumed. Export format and
  verification tests are already specified in
  `drafts/coleman_c7_data_spec.md` §6–§7 (adapt p, basis, disks).
- Known doc wart: `S_to_Q` notes a segfault path in current docs
  for feeding certain points into `coleman_integral`. Expect API
  friction; budget a probe session, save exact failing inputs.

## 4. Jacobian arithmetic: Sage vs Magma vs PARI/Python

- **Sage:** generic hyperelliptic Jacobian with Mumford
  representation `(u, v : n)`, divisor arithmetic, finite-field
  Jacobian order/abelian group, point counting. That covers R2
  step (2) of the C7 spec (compute `N·D0` in Mumford form over Q)
  and `#J(F_q)` inputs. It does **not** provide genus ≥ 2
  Mordell–Weil rank, Selmer groups, or MW bases (`selmer_rank` in
  Sage docs is elliptic-curve only). Rank/generator input remains
  Wall 1.
- **Magma:** strictly stronger here — 2-descent on hyperelliptic
  Jacobians with `RankBounds`, Chabauty implementation (genus 2
  in the cited literature), and the Balakrishnan–Tuitman general
  Coleman package. If a licence appears, Magma is the best
  cross-check for rank bounds and odd-p Coleman; p = 2 support
  still needs verification, not assumption. Without a licence it
  is unavailable: proprietary, cost-recovery subscription,
  Simons Foundation scheme covers US non-profit educational/
  scientific institutions (not individuals generally), downloads
  currently subscriber-only. The free online calculator is
  limited-use; treat as a toy cross-check, never a data source.
- **PARI/gp (already here):** number fields/class groups/units
  (Wall 1, already producing), finite-field point counts,
  power-series and Z/2^k linear algebra for R2. No Coleman, no
  genus > 1 Jacobian logarithm found. Keep PARI as primary for
  Wall 1; Sage complements, does not replace.
- **Python/sympy (already here):** Cantor/Mumford arithmetic is
  implementable in pure Python at genus 6 if Sage install is
  refused; slower to write and to trust than using Sage, but zero
  install and fully auditable. This is the fallback for R2 step
  (2) only — it does not give Coleman at p = 3.
- **Julia/OSCAR:** Coleman implementations in Julia exist in the
  literature landscape, but no evidence found in this search that
  OSCAR ships hyperelliptic Coleman integration or Jacobian
  rank/Selmer for our genera; julia is also absent. Do not plan
  around it without a fresh targeted check.

## 5. Recommendation and gates

1. **Install Sage via Miniforge/conda-forge** (main agent, when
   Jason approves the install; ~1–2 GB download, isolated env,
   record version + `conda env export`). Serialize: no Lean check
   or heavy PARI job concurrently during install or first runs.
2. **Probe gate:** C7 model at p = 3, low precision: construct
   curve over `pAdicField(3, prec)`, `coleman_integrals_on_basis`
   on known points, Mumford `N·D0` arithmetic; record time/RSS,
   exact API used, precision semantics. Kill criterion: if genus 6
   at low precision already strains 7.8 GiB or the API rejects the
   model, stop and reassess before C13/C19 promises.
3. **Production gate:** only after probe, run p = 3 annihilator
   data per spec §8 export format; independent Python verifier
   before any Lean import. p = 2 route remains R1 (Magma, licence
   permitting) or R2 (formal-group log implementation).
4. **Magma:** ask Jason whether an institutional licence exists.
   If yes, it becomes the rank-bound/Coleman cross-check; if no,
   drop it from plans instead of carrying it as a phantom route.

## 6. Sources

- Sage installation guide (conda route, distro warning, AppImage,
  Binder): https://doc.sagemath.org/html/en/installation/index.html
- Sage conda-forge install page:
  https://doc.sagemath.org/html/en/installation/conda.html
- Sage downstream/apt package names:
  https://doc.sagemath.org/html/en/reference/spkg/_sagemath.html
- Sage Linux download page (pre-built binaries discontinued,
  Docker images): https://www.sagemath.org/download-linux.html
- Conda Sage size anecdote (~350 packages, ~1 GB):
  https://raw.githubusercontent.com/matematiflo/CompAssistedMath2024/main/Sage/README.md
- Conda Sage size anecdote (~2 GB download, 5–15 min):
  https://pypi.org/project/sage-vertex-algebras
- Sage hyperelliptic p-adic field / Coleman integrals docs:
  https://doc.sagemath.org/html/en/reference/arithmetic_curves/sage/schemes/hyperelliptic_curves/hyperelliptic_padic_field.html
- BBK explicit Coleman integration, Sage implementation, p > 2:
  https://arxiv.org/pdf/1004.4936
- Chabauty–Coleman genus-3 experiments in Sage (odd p, odd model):
  https://ar5iv.labs.arxiv.org/html/1805.03361
- Sage Jacobian Mumford representation docs:
  https://doc.sagemath.org/html/en/reference/arithmetic_curves/sage/schemes/hyperelliptic_curves/jacobian_generic.html
- Magma home / subscriber downloads:
  https://magma.maths.usyd.edu.au/magma/
- Magma Simons Foundation agreement (eligibility):
  https://magma.maths.usyd.edu.au/magma/simons_details
- Magma RankBounds / 2-descent example, Chabauty tools survey:
  http://math.bu.edu/people/jbala/2020BalakrishnanMuellerNotes.pdf
- Repo: `STATUS.md`, `drafts/coleman_c7_data_spec.md`,
  `drafts/wall2_coleman_bridge_design.md`, `agents.md`.

## Friction footer

- Slowed by: install-size numbers for conda Sage are anecdotal
  (course README, unrelated PyPI package), not upstream-published;
  apt absence could in principle reflect stale repo metadata since
  `apt-get update` was out of scope. Both flagged in §1–§2 rather
  than smoothed over.
- Guessed: genus-6 p = 3 Coleman feasibility in 7.8 GiB (no Sage
  here to benchmark; published experiments are genus 3), install
  wall time on this network, OSCAR Coleman absence (negative
  search result, not a proof).
- Rule that would help: swarm briefs asking about tool
  availability should state whether read-only probes (`apt-cache`,
  `which`, `free`, `df`) are in scope and whether the answer may
  recommend an install for main-agent/Jason approval — here both
  were inferred, and a wrong inference either wastes the slot or
  oversteps.
