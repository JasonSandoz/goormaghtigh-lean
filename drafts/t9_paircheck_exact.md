# t9 paircheck — exact launch card (replacement slot)

Date: 2026-12-21 ~08:17 PST. Scope: this file only. No Lean, git,
heavy CAS, or commit by author. Consolidates
`drafts/t9_paircheck_sheet.md` (mathematics/template govern),
`drafts/t9_paircheck_queue.md` (launch mechanics govern), and
`drafts/finish_t9.md`; adds no new mathematics or caps. Main runs
it, serialized, in a free slot; this card authorises nothing.

**Artefact check (2026-12-21, this slot):** generator
`drafts/make_t9_paircheck.py`, GP `drafts/t9_paircheck.gp`, and log
`drafts/pari_t9_paircheck.log` are all still absent. The next t9
artefact must be the paircheck log (RESULT, or explicit
EXIT/failure record), not another sheet. This card is the last
paper step; citing it as progress in place of the log is the defect.

**Resource reading at writing:** MemAvailable 388 MiB, SwapFree
865 MiB (`free -m`). Below every gate below — do not launch now.

## 1. State, quotable only whole

t9 v3, **GRH-conditional**, kerDim 4 / threshold 6 / slack 2,
kerDimUpper=4, **s=4=kerDim, cond1=0, kerSigmaDim=1**, isoUsed=0,
depUsed=0, certifyMode=0, clgp order 2, verifier PASS
(0 errors, 2 warnings). ker σ = ⟨v⟩, v=(1,0,1,1),
d0Coords=(1,0,0,1), σ(d0)≠0 with 1s exactly at j=12,13,17,19,
rank σ=3<s=4. Γ=⟨D0⟩ Stoll blocked before cond2; halving off this
export is not a PASS path. The 2026-12-19 cond1=1 was void
(σ on ⟨d0⟩, s=1). A cond1 quote without `s=4=kerDim` + GRH label
in the same sentence is void on sight.

Pins (abort on drift, never adapt constants):
- `drafts/t9_selmer_fast_v3.json` sha256
  `7158fdeed7a26e31b9d76d8a582a68ae8c85eb6c061512a6cd0512bd43521944`
  (recomputed this slot, matches).
- Exporter `drafts/t9_selmer_fast_v3.gp` sha256 `791a3df1…9f6df`
  (provenance only; paircheck must not reuse its σ code).
- RESULT/verify greps from `drafts/pari_20261220_t9_selmer_v3.log`
  and `drafts/t9_v3_verify.log` (`sigmaCols=4 kerDim=4 s=4`,
  `PASS (0 errors, 2 warnings)`, `VERIFY_EXIT:0`).
- Outputs absent before generation (`test ! -e`, never overwrite).

## 2. Launch gate

- One light GP job, main-held to EXIT **and** to verifier in the
  same run. Never concurrent with live heavy CAS or a Lean check
  (serialized-slot rule).
- **Memory gate conflict, main must resolve explicitly before
  launch:** paircheck sheets require MemAvailable ≥2 GiB at launch
  minute (logged in START header; below gate = defer, never shrink
  parisize), while Jason's 2026-12-21 defaults B+D set the general
  gate at MemAvailable ≥1024 MiB + SwapFree ≥512 MiB. The stricter
  2 GiB sheet gate governs unless main records, in the START
  header, that B+D supersedes it for this job. Either way the
  current 388 MiB reading blocks launch; no silent lowering.
- Cap **300s**, never extended in-slot; expiry = record EXIT:124,
  diagnose, reprice under a new sheet.
- Exact-path wrappers only: `$HOME/miniforge3/envs/sage/bin/gp`
  (never bare `gp`), `/usr/bin/timeout`, `/usr/bin/python3`.

## 3. Generation (in-slot, main)

Main writes `drafts/make_t9_paircheck.py` (stdlib only). Before
emitting GP it asserts from the pinned JSON, pure F2: sha256 pin;
s=4=kerDim (Σ is 19×4); `sigmaPairingMatrix·kernelBasis =
sigmaMatrix`; rank Σ=3; ker Σ=⟨(1,0,1,1)⟩; `Σ·d0Coords =
sigmaD0 ≠ 0`; `localMatrix·kernelBasis = 0`;
`kernelBasis·d0Coords = d0`; shapes ambient 32×17, testCoeffs
19×17, coeff pairs `[num,den]` integer strings, den≠0;
`testCoeffs[j] = ambientGeneratorCoeffs[i]` for
`testLabels[j]="ambient_a{i}"`; supports `kernelBasis·v =
{0,2,4,5,6,8}`, `d0 = {2,5,6,8}` (0-based). Any failure: stop,
no GP emitted, report corruption; never hand-fix constants.

Generator then emits `drafts/t9_paircheck.gp`: the
`t9_paircheck_sheet.md` §3 template verbatim modulo exactly two
substitutions — `A` (32 ambient vectors) and `GAM` (19 test
vectors), each 17 exact rationals `num/den`, ascending powers
x^0..x^16, JSON order, no floats. Header carries JSON sha256 and
`v=(1,0,1,1) s=4=kerDim cond1=0 GRH-conditional`. Main records the
emitted GP sha256 and stale-constant-greps it empty of
`bnfinit|bnfsunit|idealstar|localRows|gram` — independence from
the fast Gram/coordinate path is the point.

GP job content (template governs): `nfinit(g)`,
g = x^17 + 4·Σ_{i=0}^{16} x^i; `idealprimedec(nf,2)` unique,
(e,f)=(17,1) asserted; α_v = a0·a2·a4·a5·a6·a8,
α_d0 = a2·a5·a6·a8 (1-based `a[1]a[3]a[5]a[6]a[7]a[9]` /
`a[3]a[6]a[7]a[9]`); exactly **38 raw `nfhilbert` calls**
(α_v, α_d0 against γ_1..γ_19 at 𝔓₂); no
`bnfinit`/`bnfsunit`/`idealstar`/Gram path. γ-span completeness is
the exported `rankAug=localDim=19, complete=true`, not recomputed.

## 4. Acceptance (conjunctive, pre-registered)

All of: EXIT:0 **and** log contains exactly
`RESULT t9_cond1_paircheck v_all_plus=1 d0_pattern_ok=1 calls=38`
**and** `vsigns` all +1 **and** `dsigns` −1 exactly at
12,13,17,19 **and** verifier `ok=1` / `VERIFY_EXIT:0` in its saved
log, same run. GP can exit 0 on error — EXIT:0 alone, or RESULT
flags alone, are never acceptance.

Outcomes:
- **PASS:** cond1=0 genuine modulo GRH ambient + B2a; pairing
  values raw-Hilbert-certified. Licenses Gate 2 (enlarged-Γ driver
  build, targets T1=v / T2=v+d0 per `finish_t9.md` §2) and nothing
  else — no GRH upgrade, halving still blocked, t9 not closed.
  Main folds PASS into STATUS/OBLIGATIONS same turn.
- **Sign failure** (any vbad, or vbad empty but dbad nonempty):
  Gram/coordinate or d0/Gram bug; v3 Σ withdrawn; no t9 σ claim
  either way until σ rerun via legacy `sigStage` nfhilbert path
  under a new priced sheet. Do not cherry-pick the v half; do not
  rerun hoping for new signs.
- **VOID** (EXIT:124 / no RESULT / death / preflight abort):
  establishes nothing; cond1=0 quotable only at v3-export strength.
  One retry only for a diagnosed cause, new log name, same
  cap/pins/gate; second VOID = stop and reprice with main.

## 5. Do-not list

- No search/driver/halving/cond2/Coleman spend before paircheck PASS.
- No cap extension, gate lowering, parisize shrink, or constant
  adaptation in-slot; no target vectors carried across a re-export.
- No off-target class or box exhaustion quoted as cond1 repair /
  nonexistence (post-Gate-1 routing: `finish_t9.md` §4).
- Nothing committed/pushed/submitted without Jason approval;
  no Magma (no licence).

## Friction footer

- Trouble: a 300s light job is the whole t9 critical path, blocked
  only by memory (388 MiB at writing), while sheets accumulate over
  zero gate artefacts; additionally two memory gates now coexist
  (sheet 2 GiB vs defaults B+D 1024 MiB) with no recorded precedence
  for this job — an in-slot ambiguity at exactly the launch minute.
- Guessed: nothing numeric new — pins, supports, sign positions,
  38 calls, cap 300s carried from the paircheck sheets; JSON sha256
  recomputed and artefact absence + `free -m` checked this slot.
  Cap/parisize remain unmeasured estimates from adjudication.
- Rule: when a general defaults decision changes a resource gate,
  main records per-job precedence in the launch card the same turn
  (stricter sheet gate governs until explicitly superseded in the
  START header); blocked-curve cards open with dated artefact
  absence + fresh resource reading, and the next artefact is the
  gate log or a withdrawal record — prune this card into the exec
  record when Gate 1 lands.
