# swarm84 9/10 — t9 next gate: paircheck PASS-shaped + R4b pending fold

Date: 2026-12-21. Scope ONLY this file. NO Lean/git/heavy/dispatch
by author. Sources: `final_t9.md`, `final_delta.md`,
`apply_r4b_fold_card.md`, `apply_t9_search_boxes.md`,
`swarm83_bank_ledger.md`, `swarm83_runs2.md`, driver header/shas
measured read-only at writing.

## State, labels whole (never shorten)

Leaf R1.H2.R1.H1 (Branch A, y≡0 mod 6) first; H2 OPEN
(~81% unconditional / ~55% LTS-submittable, judgement, unchanged).
Nothing solved, nothing uploadable to Left to Solve.

t9 v3: **GRH-conditional**, kerDim s=4, threshold 6, slack B=2
(tightest, with t12), cond1=0, kerSigmaDim=1,
ker σ=⟨v=(1,0,1,1)⟩, d0Coords=(1,0,0,1), isoUsed=0,
clgp order 2, verifier PASS, δ_unit=0, δ_class≤2 still owed /
δ_class still unbounded. Γ=⟨D0⟩ halving blocked by the genuine
cond1 defect; enlarged-Γ repair iff a second generator D1 has
coords(D1) ∈ {T1=(1,0,1,1), T2=(0,0,1,0)}. Off-target coords =
finite-index exit, never cond1 repair. Existence not guaranteed,
ceiling r∈{2,4}; box exhaustion is evidence, never NONE-EXIST,
never an r=2 proof.

## The two pending folds (both UNBANKED — quote as such)

1. **Paircheck PASS-shaped, not banked PASS.** GHA 50848701579,
   completed/success, authoritative (supersedes void 50846501482:
   GP syntax errors, EXIT:0/no RESULT):
   `RESULT t9_cond1_paircheck v_all_plus=1 d0_pattern_ok=1 calls=38`,
   EXIT:0 as quoted in drafts. Per `swarm83_bank_ledger.md` its
   1,290 B artifact (expires 2027-03-21) is UNBANKED — no banked
   `slot.log`+sha256+verifier in repo yet, and it is banking
   priority #1. Until banked, every quote carries "PASS-shaped,
   UNBANKED"; the cond1=0-genuine conclusion rides on that fold.
2. **R4b result pending fold — verdict unknown.** GHA 50850919084,
   R4b t9 certify diag `T=9 MODE=diag`, cap600 frozen, head
   `cabb6b7…` (per runs2 local record): completed/**failure**
   17:02:20Z, 384,087 B artifact UNBANKED, diag verdict only in
   the artifact. Run conclusion is never acceptance: "failure"
   does **not** select a branch — do not read it as EXIT:124,
   cert=0, or ABORT until `slot.log` RESULT/EXIT is parsed.
   Prior baseline: PHASE 1 `passing p=12502027/47685028` (26.2%),
   EXIT:124 @cap600. R4b is a parallel δ slot, not a gate for
   the enlarged-Γ lane; enlarged-Γ repair is owed in every branch.

   Pre-registered branches (`apply_r4b_fold_card.md`, pick exactly
   one from artefact): A cert=1+EXIT:0 ⇒ t9 δ_class paid, GRH
   label shrinks for t9 only, cond1 untouched, δ order → t12;
   B EXIT:124 ⇒ pricing only (rate/RSS/extrapolation vs 26.2%/
   ~2,290s), R4d priced not authorised, no cap raise, longer cap
   = Jason decision; C EXIT:0 missing RESULT / GP syntax ⇒
   failure, void, no rate/RSS quoted; D cert=0/ABORT/asserts ⇒
   finding verbatim, audit before any new slot. Acceptance =
   RESULT/EXIT + saved fresh log
   `drafts/pari_20261221_t9_certify_diag_gha.log` + sha256 +
   verifier greps/rate recompute, same fold; docs STATUS/plan/
   README/OBLIGATIONS/status sheet same turn, labels whole.

## Driver state — one step moved since final_t9

`drafts/t9_gen_search.py` now EXISTS and is byte-identical to
`drafts/impl_t9_gen_search.py`: both sha256
`cac12c4f94d57564aa236277ca403e6d97fc5389b7608198b60aa878d40cca1e`
(measured at writing; final_t9's "installed driver absent" is
superseded). Export pin matches: `drafts/t9_selmer_fast_v3.json`
sha256 `7158fdeed7a26e31b9d76d8a582a68ae8c85eb6c061512a6cd0512bd43521944`.
Calibration on record: `CALIBRATE_OK aux=64
cond_hash=ed62d28dd5f85de4 d0Coords=1001 planted_u0=pass`.
Still skeleton only: `stage_a_int/stage_b/stage_e` raise
NotImplementedError; exact-stage verifier not filled. So the
next gate is verifier+boxes, **not** a search dispatch — and
recalibration at the installed path reproducing CALIBRATE_OK
exactly is still owed as a logged artefact (drift = STOP, never
re-derive targets from a drifted export/driver).

## Next gate, in order (main-held)

1. Bank 50848701579 then 50850919084 (risk order per ledger):
   download `heavy-slot-log`, extract `slot.log` only, fresh-dated
   name, sha256 + verifier; fold R4b branch A–D same turn.
   Neither quoted as checked/PASS in STATUS before this.
2. Recalibrate installed driver; reproduce CALIBRATE_OK line
   exactly, log EXIT+RESULT (missing RESULT = failure at any EXIT).
3. Fill exact-stage verifier before any box: Mumford identity
   v²≡4f₉+1 (mod u) over Q + δ-coords from pinned export; GP
   per-row assignments, `quit;`, definitions-load toy RESULT.
   Toy gate hard precondition: u=y ⇒ (1,0,0,1) (α-sign anchor —
   planted-u0 checks plumbing, not sign; no known D1 exists to
   check against later), u=y² ⇒ 0, planted-u0 pass, mutation/
   refusal controls.
4. Fill boxes A-int → B1/B2 → benchmark gate (measured tests/sec;
   projection over remaining cap = STOP, no in-slot extension,
   no silent shrink) → B3 → E1. First slot A-int+B1–B3+E1 =
   8,175,095 tests, cap3600 frozen, GHA kind=python parallel
   per-target; outputs absent before launch, checkpoint per
   (stage,d,chunk) so expiry exports scanned/survivors honestly.
5. Conjunctive acceptance from artefact `slot.log`: EXIT verbatim
   + RESULT (stage/box/tests/cond-hash/driver sha/head/elapsed/
   peak RSS) + survivor JSON (string coeffs) + same-slot verifier
   recomputing every hit's coords. Hit counts only coords∈{T1,T2}
   independently recomputed; off-target labelled OFF-TARGET;
   exhaustion states box exactly + ceiling sentence, licenses only
   next priced stage or CT gate.
6. Same-turn fold into STATUS/plan/OBLIGATIONS/status sheet,
   labels whole; replacement work launched before reporting.

## Ceiling — D1 alone closes nothing

Even a verified D1 leaves owed: cond2 4-coset generalisation
Γ=⟨D0,D1⟩ (saturation UNKNOWN), Coleman p=5 annihilating
log D0+log D1 (dim 6, α₀-unit/c_e gate, never j0), Lean row
naming D1, δ_class≤2 (unless R4b branch A already paid it),
theory fields B1/B2a/B2b/B3/C1/C2. No halving/cond2/Coleman off
the v3 export; no bare "H1"; no silent cap/N escalation; nothing
committed/pushed/submitted without Jason approval.

FOLD: t9 (GRH-conditional, s=4/threshold 6/B=2, cond1=0 genuine-shaped, δ_class≤2 owed) next gate = bank paircheck 50848701579 (PASS-shaped UNBANKED, priority #1) + fold R4b 50850919084 (completed/failure, verdict only in UNBANKED artifact, branch A–D unselected — conclusion ≠ EXIT) in parallel with enlarged-Γ lane, where driver install is now done byte-identical (sha cac12c4f…cca1e, export pin 7158fdee…21944) but recalibration log + exact verifier/toy gate + boxes A-int/B/E1 (8,175,095 tests, cap3600 frozen) are still owed before any search dispatch; D1∈{T1=(1,0,1,1),T2=(0,0,1,0)} alone closes nothing, exhaustion never NONE-EXIST, H2 OPEN ~81%/~55% unchanged.

## Friction footer
- Trouble: state moved under the sheets twice in one hour —
  final_t9's "driver absent" and runs2's "R4b in_progress" were
  both superseded before this sheet (driver installed 17:02,
  R4b completed/failure 17:02:20Z), yet both results remain
  UNBANKED, so the lane's quotable state is still PASS-shaped /
  verdict-unknown. This is ≥9th t9 prep sheet vs zero banked
  t9 gate logs today; expiry clauses keep being breached by
  staffing, this sheet included.
- Rule: t9 lane returns unstaffed after this sheet until a
  banked artefact lands (paircheck/R4b slot.log+sha, or filled
  driver+toy-verifier RESULT, or dated STOP); briefs must name
  the artefact waited on. Measure next swarm by artefact kind:
  target ≥1 banked t9 log, 0 new t9 prep sheets; keep/revise/
  prune per agents.md loop.
