# t9 cond1 adjudication — 2026-12-19 fast cond1=1 vs v3 cond1=0 (swarm21 7/10)

Date: 2026-12-20. Scope: this file only. No Lean, no git, no CAS
run by author (pure F2 recomputation from the exported JSON only);
nothing committed/pushed/submitted.

Sources: `drafts/t9_selmer_fast.gp` +
`drafts/pari_20261219_t9_selmer_fast2.log` (the 2026-12-19 RESULT;
fast1 died earlier on a stale C7 class-group assert and produced no
t9 RESULT), `drafts/t9_selmer_fast_v3.gp` (sha256 `791a3df1…f6df`) +
`drafts/pari_20261220_t9_selmer_v3.log` (EXIT:0) +
`drafts/t9_selmer_fast_v3.json` (sha256 `7158fdee…1944`) +
`drafts/t9_v3_verify.log` (PASS, 0 errors, 2 warnings);
`drafts/sigma_export_patch.md` §1/§7, `drafts/t9_halving_diag_pricing.md`
§1, `drafts/generic_selmer_verifier.py:561-585`.

## 0. Verdict

**Genuine. The v3 cond1=0 stands; the 2026-12-19 cond1=1 was void,
not contradicted.** The two runs did not compute the same σ: the
fast run restricted σ to the 1-dimensional subspace ⟨d0⟩ (s=1), so
its cond1 tested only σ(d0)≠0 and never looked at the other three
kernel directions. The v3 run computes σ on the full kernel basis
(s=kerDim=4) and finds a genuine extra direction
v=(1,0,1,1) ∈ ker σ, v ∉ {0, d0Coords=(1,0,0,1)}. This is exactly
the ⟨d0⟩-only vacuous-cond1 failure already recognised for the
t4/t5/t6/t8 v2 exports (STATUS.md; verifier comment at
`generic_selmer_verifier.py:561`); t9's fast script had the same
shape and was not flagged at the time. No basis, candidate-pool, or
exporter artefact is needed — or available — to explain the flip
(§3). Remaining caveats are the standing ones, unchanged by this
adjudication: GRH-conditional ambient (certifyMode=0/result=0,
clgp order 2) and the THEORY-BRIDGE-B2a/Stoll-S1a pairing
identification (§3, last two rows).

Consequences: quote t9 only as v3 + GRH-conditional + ker4/
threshold6/slack2 + s=4 + cond1=0/kerSigmaDim=1 + verifier PASS
(0/2). The kerDim≤threshold bound is unaffected. t9 halving/cond2
stays blocked off this export (`t9_halving_diag_pricing.md` §1);
the routes are enlarge Γ by a class with δ-image v, or Coleman
true-Ann for t9 — both separate sheets. Stale cond1=1 shorthand
still present at `drafts/branchA_t9t10_export_queue.md:26`,
`drafts/lts_coleman_p5_bridge.md:24`,
`drafts/lts_packaging_plan.md:29` should be struck on next docs
fold-in (not edited here; disjoint scope).

## 1. Side-by-side: what actually differed

| | 2026-12-19 fast (`t9_selmer_fast.gp`) | v3 (`t9_selmer_fast_v3.gp`) |
|---|---|---|
| Caller (the only σ-relevant diff) | `:1047` `sigStageFast(gens,32,9,dec[1][1],10, matrix(32,1,i,j,d0[i]), d0, [1])` | `:1074` `sigStageFast(gens,32,9,dec[1][1],10, kerBasis, d0, d0coordsSig)` |
| Bmat / s | single column d0, **s=1** | `kerBasis=matker(M)` 32×4, **s=4=kerDim**; header `:16` "Sigma wrt Bmat=full kernel basis (s=kerDim); cond1 canonical" |
| d0coords | `[1]` (trivially) | `d0coordsSig=[1,0,0,1]`, solved + asserted `kerBasis*d0coordsSig=d0` |
| Σ = pairAmb·Bmat | 19×1, the single column σ(d0) | 19×4, rank 3 |
| kerSigmaDim / cond1 | 0 / **1** | 1 / **0** |
| RESULT | `rank=28 kerDim=4 sigma_rank=19/19 cond1=1 g0ok=1 isoUsed=0 depUsed=0 GRH=1 clgp=[2,…]` | `schemaVersion=2 rank=28 kerDim=4 threshold=6 slack=2 kerDimUpper=4 gate=PASS_threshold Md0ok=1 kerEqD0=0 certOk=1 certifyMode=0 certifyResult=0 sigma_rank=19/19 cond1=0 g0ok=1 isoUsed=0 depUsed=0 clgp=[2,…]` EXIT:0 |

Everything upstream of the caller is the same computation, and the
logs prove it entrywise: identical disc/index/sign, clgp, fu=8,
dec types, |S_K|=23, principal-gen eexp lines, d0, Md0=0,
witnesses, and **identical M and ker matrices** (author-checked:
the `M=[…]` and `ker=[…]` log lines hash identically in both logs,
sha256 prefixes `8a51320b…` / `3b97c5af…`). The `sigStageFast` body
itself is byte-identical between the two scripts (lines 455–519 vs
459–523; same candidate pool, greedy selection, Gram/coordinate
pairing, cond1 formula). The remaining diffs are export-only or
inert here: schema-v2 JSON/kernelCert/gate fields, `coeffrow`
13→17, fastJson gram labels for all 7 places, fu/rest asserts, and
isoComplete norm-test sets at 9311/548201 (`[2,p]`→`[7,9311]`/
`[3,548201]`) — isoUsed=0 in both runs, so that path never fired.

## 2. Why s=1 cond1=1 was vacuous, and what v3 found

cond1 in `sigStageFast` (both scripts, verbatim logic): if the test
rows are complete (rankAug=localDim=19),

```
cond1 = (kerDimSigma == 0) || (kerDimSigma == 1 && kerBasisSigma == d0coords)
```

i.e. Stoll (1) ker σ ⊆ ⟨d0⟩, with ker σ taken **inside the column
space of Bmat**. At s=1 that column space is ⟨d0⟩ itself, so
ker σ ⊆ ⟨d0⟩ holds by construction and cond1 reduces to
"σ(d0)≠0" (kerSigmaDim=0) — `sigma_export_patch.md:384` already
notes "cond1 automatic at s=1" for C7, where kerDim=1 makes s=1
the full basis and the test honest. At t9 kerDim=4, s=1 silently
dropped 3 of 4 directions. The old RESULT line carried no s token,
which is how it read as a full cond1=1 row alongside t10/t11.

v3, recomputed by author in pure F2 from
`t9_selmer_fast_v3.json` (no CAS): Σ=`sigmaMatrix` is 19×4,
rank 3; `sigmaPairingMatrix·kernelBasis = Σ` exactly;
`sigmaPairingMatrix·d0 = sigmaD0 = [0,…,0,1,1,0,0,0,1,0,1]`
(weight 4, nonzero — the one fact the fast run did establish);
ker Σ = ⟨v⟩, v=(1,0,1,1), Σv=0; d0Coords=(1,0,0,1),
Σ·d0Coords=sigmaD0≠0, so d0∉ker Σ and ker Σ⊄⟨d0⟩ in the strong
form. In ambient coordinates B·v=(1,0,1,0,1,1,1,0,1,0,…,0)
(weight 6; support a0,a2,a4,a5,a6,a8), M·(B·v)=0, B·d0Coords=d0.
`sigma_rank=19/19` in both RESULTs is rankAug — the 19 test
elements γ_j span K₂*/K₂*² (sel=19, all ambient_a labels,
ambientCandidateRank=19) — **not** rank Σ (=3). It certifies the
rows are a complete test set; it says nothing about ker Σ and
does not rescue cond1.

## 3. Artefact hypotheses, ruled in/out

- **Basis choice — ruled out.** kerSigmaDim and "ker Σ=⟨d0⟩ or
  not" are invariant under change of kernel basis (Σ ↦ Σ·U,
  d0Coords ↦ U⁻¹d0Coords, U∈GL₄(F2)); rank Σ=3<4 in any basis, and
  σ(d0)≠0 is basis-free. No re-basing makes cond1 true.
- **Ambient-candidate / test-row artefact — ruled out.** Same
  pool, same greedy selection, same 19 selected rows in both runs;
  rankAug=19/19=localDim with complete=true, so by nondegeneracy
  of the Hilbert pairing a kernel vector pairs trivially with
  every γ_j iff it is a local square at 𝔓₂ (`sigma_export_patch.md`
  §1). Adding more test rows cannot shrink ker Σ further; the
  rows already span the dual. (A pairing-*value* bug is a
  different hypothesis — see B2a row and §4 test B.)
- **Exporter/JSON artefact — ruled out.** Verifier PASS (0/2)
  recomputes Σ, ker Σ, cond1 from exported matrices and now
  hard-checks s=kerDim (`generic_selmer_verifier.py:561-585`,
  the gate the fast export predates — it had no JSON at all);
  kernelCert identities certOk=1 (M·B=0, L·B=I, B·L+C·M=I,
  B·d0Coords=d0); author's F2 recomputation above agrees.
- **Script drift elsewhere — ruled out.** §1: M, ker, d0,
  witnesses, ambient gens identical; σ body byte-identical; the
  caller Bmat is the sole σ-relevant change.
- **GRH / fake-Selmer — open, but not a discrepancy explanation.**
  kerDim=4, hence the very existence of v as a Selmer direction,
  is GRH-conditional (uncertified bnfinit, clgp order 2, certify
  EXIT:124 on record; fake=selmer via Cl_S[2]=0 + B2b). If the
  true ambient/Selmer were smaller, v might not be a true Selmer
  class and true cond1 could differ. But that caveat applied
  equally to the fast run and cannot rehabilitate its cond1=1,
  which was void at any GRH status. Quote cond1=0 with the GRH
  label in the same sentence, always.
- **Pairing identification (B2a/S1a, Gram calibration) — open,
  standing.** Σ is computed via fast coordinates + Gram matrix
  (nfhilbert-calibrated on reps, spot-checked per place in-log,
  g0ok=1, sigmaD0=pairvec(−z) asserted). If that identification
  were wrong, both runs' σ values would be wrong together; it
  does not explain the flip. Test B below closes it for the two
  vectors that matter (v and d0) independently of the Gram path.

## 4. Exact next test

No rerun of the Selmer exporter is needed or wanted. Two steps,
in order; step A is already satisfied by §2's recomputation and
is recorded here so main can re-run it verbatim as a gate.

**A. Zero-CAS F2 gate (seconds, any agent).** From
`t9_selmer_fast_v3.json` assert all of: s=4=kerDim;
`sigmaPairingMatrix·kernelBasis=sigmaMatrix`; rank Σ=3;
ker Σ=⟨(1,0,1,1)⟩; `sigmaMatrix·d0Coords=sigmaD0≠0`;
M·kernelBasis=0; kernelBasis·d0Coords=d0. Expected: all pass
(author-verified 2026-12-20). Any failure = exporter/JSON
corruption, stop and re-export; success = discrepancy fully
explained by the s=1→s=4 caller change, no further adjudication.

**B. Independent pairing check (one light GP job, main-serialized,
cap 300s; not heavy CAS — nfinit + 38 nfhilbert calls, no
bnfinit/bnfsunit/local-row search).** Purpose: confirm v is a
local square at 𝔓₂ via raw `nfhilbert`, bypassing the fast
Gram/coordinate path entirely. Spec: g=x^17+4·Σ_{i=0}^{16}x^i;
rebuild ambient gens a0..a31 from exported
`ambientGeneratorCoeffs` (32×17 rational pairs) and test elements
γ_1..γ_19 from `stollSigma.testCoeffs` (19×17) as Mod(·,g);
α_v=a0·a2·a4·a5·a6·a8 (B·v support, §2);
α_d0=a2·a5·a6·a8 (d0 support); P2=idealprimedec(nf,2)[1].
Assert/print `nfhilbert(nf,α_v,γ_j,P2)=+1` for all j=1..19, and
`nfhilbert(nf,α_d0,γ_j,P2)=(−1)^{sigmaD0_j}` for all j (control:
signs −1 exactly at j=12,13,17,19), plus γ-span control
rankAug already exported. Acceptance line:
`RESULT t9_cond1_paircheck v_all_plus=1 d0_pattern_ok=1 calls=38`
+ EXIT:0. Interpretation: pass ⇒ cond1=0 genuine modulo GRH
ambient + B2a identification of σ itself (the pairing values are
then raw-Hilbert-certified); any α_v sign −1 ⇒ Gram/coordinate
bug, v3 Σ withdrawn, sigma stage rerun via legacy `sigStage`
nfhilbert path before any t9 σ claim either way; d0-pattern
failure alone ⇒ d0/Gram construction bug, same withdrawal.
Until B lands, cond1=0 is quotable at v3-export strength
(verifier PASS, B2a label travelling); B upgrades the pairing
values, never the GRH label.

## Friction footer

- Slowed: the 2026-12-19 RESULT carried no s/Bmat token, so a
  ⟨d0⟩-only σ read as a full cond1 row in three downstream
  sheets; adjudication required diffing caller lines, not logs
  (logs agree everywhere except cond1 itself).
- Guessed: nothing numeric; §2 F2 values recomputed from JSON,
  M/ker identity hash-checked across logs. Test B cost (300s cap)
  is an estimate from in-log spot-check call counts, not measured.
- Rule that would help: every σ RESULT line and every quoted
  cond1 row must carry `s=<n>` next to cond1 (as v3 verify logs
  now do: sigmaCols/kerDim/s), and cond1 quoted without s=kerDim
  is void on sight — same gate the verifier already enforces on
  JSON, extended to log-line quoting in STATUS/sheets.
