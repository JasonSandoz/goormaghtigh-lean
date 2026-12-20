# H2 risk register

Scope: closing `R1.H2` (`x^2+x+1=R_{2t}(y)`) unconditionally in repo,
then Left-to-Solve (LTS) packaging. State at writing (2026-12-19):
H2 OPEN, everything uncommitted per Jason decision until both walls
finish. This register is a planning draft, not evidence: every
"mitigation" below still needs its named check log / CAS log /
obligation row before any claim upgrades. `STATUS.md` remains the
single source of truth; if this file and STATUS disagree, STATUS wins
and this file is stale.

Severity = impact on unconditional closure if risk materialises.
Likelihood = current best judgement, not measured. Owner = main agent
unless named. Review after every swarm / CAS gate (agents.md loop).

## Top risks (closure-critical)

| # | Risk | Sev | Like | Trigger / early warning | Mitigation / fallback | Gate |
|---|------|-----|------|--------------------------|------------------------|------|
| R1 | Selmer matrix kernel exceeds threshold `dim Sel ≤ t-3` at some curve (esp. Branch A zero-slack: ambient unit dim `t` is 3 above threshold, unlike Branch B) | Critical | Medium | Exported ker dim `> t-3`, or `= t-2` (unit bound sharp, Selmer alone insufficient) | Pre-registered outcomes per t (pass / marginal / stop); marginal → Stoll bypass, 4-descent, rank-`t-2` Coleman, MW sieve; stop → park t, do not spend Coleman | C7 export first (ker target 1), then t8 pilot before scaling Branch A |
| R2 | Coleman lead gate fails: no annihilator row with unit lead coefficient (`v3(c0)=0` Branch B p=3; `3∤a0` Branch A disks; `v5(c0)=0` / a0-unit for 3∣t p=5) | Critical | Medium | Sage probe returns all rows divisible by p at a disk | Subdisk refinement (mod 9/27, cap 3^4 Branch B); more annihilator rows; MW sieve; alternative good prime; p=2 formal-group / Magma decision (Jason) | C7 p=3 lead gate before any C13/C19/Branch A Coleman spend |
| R3 | Sage unavailable / BBK Coleman API or scaling fails (genus up to 20, Frobenius cost; p=2 outside Sage/BBK tools) | High | Medium | Install failure (already seen: python pin), `--probe` API mismatch, genus-13+ timeout/RSS blow-up on ~7.8 GiB machine | Conda python=3.12 env retry; probe t7 → t8 scaling measured before promising large t; Stoll bypass reduces generator need but not Coleman; Magma institutional access question for Jason | Sage `--probe` + `--probe-coleman` at t7 |
| R4 | `bnfcertify` C13/C19 does not finish in usable time (C13 running >25 min at last check; C19 deg 37 uncertified) → h_K=1 stays GRH-conditional | High | Medium | Certify exceeds timebox (pre-registered: >24h C13) | Quotient certify `bnfcertify(bnf,1)`: trivial computed + quotient direction ⇒ h_K=1 unconditional (units uncertified; re-run `bnfinit(P,1)` before importing units); fake-Selmer + Stoll route is robust to uncertified h_K / ker ψ≠0 | C13 certify result, then C19 quotient/full |
| R5 | MW generator span insufficient for annihilator rows when rank > 1 (known points give only D0 at every t; C13 needs extra classes, C19 up to 5) | High | Medium | Mumford divisor search exhausts budget with too few independent classes | Parity cut (C13: 1 extra forces rank 3; C19: 4 extra forces rank 6, 5th still needed for finite index); Stoll Γ=⟨D0⟩ bypass (needs σ-matrix in exporter pre-run); Cassels–Tate only if search stalls (naive CT matrix is identically zero — needs local covering data) | σ-matrix added to all exporters before they run; C13 search before C19 |
| R6 | Normalisation / convention mismatch silently invalidates imported data (fake vs true Selmer, δ(D0)=-z anchor, S set, model bad primes e.g. 269 at C13, coordinate conventions desk/Sage, torsion subtracted or not) | Critical | Medium | d0 ∉ ker M; isotropy assertion fails; minimal-S kernel disagrees; G0 pairvec mismatch | N0–N6 pinned before import; assertions fail loudly in export scripts; verifier recomputes identities/witnesses; 269 audit stage with enlarged-S variant pre-registered; known-points table pinned, false point (2,90) deleted | C7 calibration end-to-end before C13/C19 trust |
| R7 | Labelled hypothesis is false as quantified (precedent: BHV `BHVOddLehmerHyp` false, Q=0 counterexample survived a repair round; `closed_small: y≤2000 → False` undischargable as stated; tail form `tail=y²K` false) | Critical | Medium | Counterexample search / quantifier sanity check at structure creation | False-quantification sanity check rule; per-field OBLIGATIONS rows at creation; no vacuous fields; pronic19 rerouted to unconditional non-Wieferich kill + bridge; BHV Q≠0 repair patch | Every new structure/field; BHV repair recheck |
| R8 | Branch A 3∣t curves (t=6,9,12,15,18,21): p=3 bad reduction, p=5 multi-disk Coleman untested, no mod-5 restriction from y%12=0 | High | Medium | p=5 lead gate fails on any of 2–6 disks; Sage genus 5–20 scaling | p=5 design + checked p5 bridge; t12 Exact-3-shaped at p=5, t15 backup p=11; gate failure → more rows → subdisk → sieve, not silent prime switch; Selmer-gate before Coleman spend | t6 pipeline (threshold 3, zero slack) after t8 pilot |
| R9 | Assembly gaps leave slices uncovered despite curve closures (y≤2000 dispatch, pronic t≥2521, t=22 wiring, y%4=2 kill unwired, hensel_split module missing, small-t t∈{3,4,5} exhaustiveness) | High | Low–Med | Coverage verifier < 970/970; dispatch theorem missing a case | Coverage machine-verified 970/970, 323 literal cases; assembly restatement + t22 y≤4096 checked; wiring patch specified verbatim; hensel rename + check-extension patch sequenced | Assembly wiring check EXIT:0 |
| R10 | Pronic bridge orientation dispatch harder than general-k core (134 mixed patterns over pronic19; even-t pronic not covered) | Medium | Medium | Per-pattern kill unavailable in finite search | r=2 bases (72/272/992) pipeline test first; aligned patterns die by existing lemmas; ~48 per-base certificates generated; even-t flagged explicitly | General-k bridge EXIT:0 (blocked on hensel rename) |

## Formalisation / packaging risks

| # | Risk | Sev | Like | Trigger | Mitigation |
|---|------|-----|------|---------|------------|
| R11 | Wall 2 bridge fields C1–C3 / B1–B3 cannot be discharged at certificate strength assembly consumes (design docs must state consumed strength; ortho bound vacuous without `ortho_mod`; integer annihilator rows are mod-2^prec reductions) | Critical | Medium | Instantiation skeleton fails to typecheck against real data shapes | Finite layers already checked (F2 kernel, p2/p3/p5 bridges, glue, general certs); C7 end-to-end instantiation gate before scaling; labelled fields stay labelled, never absorbed |
| R12 | Lean check environment: no Lake project, hand-assembled LEAN_PATH, hg_full 798-module closure not built here, ~7.8 GiB RAM; parallel checks OOM / false failures | High | Medium | Check killed, memory pre-flight fails, elapsed blow-up | Serialized checks, main agent only; quiesce swarm before Lean; smallest-first queue; hg_full copy explicitly unchecked, not cited as green |
| R13 | Submission pin drift: repo Lean v4.34.1 vs LTS v4.33.1; Mathlib/OAI pins; wholesale imports forbidden (minimal imports rule) | Medium | High | Port check fails at v4.33.1; import-closure lint flags | Import audit per file (R3: 16→10 target); LTS lint (no sorry/axiom/native_decide/macro/#-commands/double-quote); pin check before any submission claim |
| R14 | LTS single-file budget exceeded (H4 slice 7766 lines / 1411 decides vs ~1300 line / ~200 decide soft ceiling; R3 is last of 3 reduction slots) | High | High | Packaged file over CI 30 min / ~7 GB | Packaging plan per leaf; H1 tail not packageable as-is — do not burn R3 slot until leaves fit; nothing submitted without Jason approval |
| R15 | Spectral adapter copies drift (4 copies, hg_full unchecked) | Medium | Medium | Corollary present in 3 copies, absent/stale in 4th | Copy-adapted-imports-verbatim rule; drift check on material change; STATUS names which copies are checked |
| R16 | External computation claims imported without provenance (tool/version/params/GRH flag; dimension claims without normalisation declaration) | High | Medium | Export JSON missing provenance tokens; verifier flag-consistency failure | Provenance schema in exporters + generic verifier (35 mutation tests); GRH-conditional never upgraded silently; CAS logs self-describe, STATUS updated same turn |

## Process risks

| # | Risk | Sev | Like | Trigger | Mitigation |
|---|------|-----|------|---------|------------|
| R17 | Uncommitted work loss: ~85+ files uncommitted by design until walls finish; single machine | High | Low | Disk/VM failure before commit | Jason decision stands (leave uncommitted); mitigate only by keeping STATUS/logs current so work is reconstructible; flag to Jason if file count grows materially — do not commit unilaterally |
| R18 | Swarm scope collisions / stale briefs (disjoint scopes violated, agents re-derive settled facts, status scattered across STATUS/drafts/logs) | Medium | Medium | Two agents edit same file; brief cites superseded estimate | Disjoint file scopes per swarm; briefs name green lemma signatures, checked files, installed tools, S + bad-prime set; critical rows updated same turn a check/CAS log lands |
| R19 | CAS queue contention: one heavy CAS at a time (bnfcertify vs Selmer export vs Sage) on 4 CPUs; GP parse traps (top-level multi-line statements, reserved `theta`, trailing comments) waste CAS slots | Medium | High | Export script parse-fails after queue wait; two heavy jobs overlap | Syntax-check + main()-wrap before queue; σ-matrix patch pre-run; stage timing + RESULT/EXIT lines in every log; `quit;` terminator |
| R20 | Estimate / claim inflation: conditional results reported as closed (precedent: "pronic closed modulo BHV" overstated sequence-level result; frontier header 863/970 did not reconcile) | High | Medium | README/plan wording stronger than STATUS | Claim discipline in STATUS; do-not-write list in status drafts; parsed/machine-verified counts authoritative over headers |

## Kill criteria / decision points (pre-registered)

- Ker dim > threshold at C7 or t8 pilot → stop scaling that route,
  diagnose normalisation before any further CAS spend.
- Coleman lead gate fails after subdisk refinement at C7 → Jason
  decision: Magma access vs p=2 formal-group route.
- bnfcertify C13 > 24h → quotient certify; C19 likewise queued.
- Generator search exhausts budget at C13 with Stoll cond1 failing →
  Cassels–Tate / Magma gate, timeboxed, before C19 search spend.
- Any labelled field found false as quantified → repair + recheck
  consumers same turn; do not wire around it silently.
- Walls done = Wall 1 imported/recomputed Selmer data +
  unconditional `dim Sel ≤ t-3` in checked Lean; Wall 2 certificate
  bridge end-to-end on C7 EXIT:0 standard axioms, reusable C13/C19.
  Only then commit/push, with Jason approval.

## Friction footer

- Slowed by: risk facts scattered across STATUS, pipeline drafts,
  and swarm handoffs; several mitigations (σ-matrix, Sage probe,
  certify) are in-flight, so likelihoods will stale fast.
- Guessed: likelihood ratings (judgement, not measured); R17 file
  count from last STATUS update.
- Rule that would help: every gate result (CAS log, check log, lead
  gate) updates this register's trigger column same turn, like
  STATUS; a risk with no named gate is not yet a managed risk.
