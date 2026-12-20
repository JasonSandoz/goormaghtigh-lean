# STATUS append sheet — 2026-12-19 11:42 PST

Apply: append §1 verbatim to STATUS.md (after current last line,
"H2 OPEN."), then apply the §2 in-place pointer corrections.
STATUS.md itself untouched by this sheet's author. No Lean/git/
heavy CAS run; light Python re-verification of the Hensel roots
below only.

## §1 Append block (verbatim)

```markdown
## Update 2026-12-19 ~11:42 PST (sweep bypass; Coleman S-centred)

- Spectral Branch A: p=3 already credited Active at full jet
  depth m=t·v3(y) on y≡0 (mod 12) — that is how the tail gets
  t≤22; no rerun knockout. F(t)<0 for t≤18 (F(18)≈−0.0087 at
  every q), so t=17/18 admit NO spectral height bound at any
  constant; Selmer/Coleman remains their only route, t=18 now
  the worst Branch A curve. F(20),F(21)>0 give height bounds
  once the Branch A constant 202/100 (audit arithmetic,
  required ≈2.0197; unified constUB=2.35 is worst-branch) is
  landed as a checked corollary: t=20 y<1.8×10^6, t=21
  y<12800 (exact cutoffs in drafts/branchA_const202_corollary.md;
  rounded bounds are budgeting-only, never consumable).
- t=20/t=21 sweep bypass (drafts/t20_t21_sweep_certificate.md,
  height_sweep_general.md): q≡2 (mod 3), q−1∣2t sieve primes
  at t=20 are q=5,11 AND q=41 (allowed residue {0} mod 41),
  forcing 2460∣y on Branch A; with q=17,23 only 19 survivors,
  each killed by a witness prime ≤53. t=21: sieve primes
  29,17,59,47 leave 24 survivors, likewise witness-killed.
  Exploratory brute force already run, no hits: t=20 all
  150,000 y≡0 (mod 12) ≤1.8×10^6, t=21 all 1,083 ≤1.3×10^4
  (drafts/t20_t21_sweep.py, sweep_20261219_t20_t21.log) —
  exploratory evidence, NOT discharge. Certificate design:
  generalised kill_mod_residue (t22 pattern) + one Bool
  range-decide per curve + per-survivor witness kills,
  168 decide certificates, modulus ≤59, est. 1–4 min check
  (unmeasured). Gates before t=20/21 close: G1 checked
  202/100 corollary with exact integer bounds, G2 sweep to
  the exact bound, G3 checked finite certificate, then wire
  into curve_A. Until G1–G3 land: C70 ECM and degree-41
  bnfinit are OFF the critical path, parked not deleted
  (drafts/cas_queue_reorder_1137.md); revive only if G3 fails.
- Coleman C7 p=3 RESOLVED (supersedes "lead gate BLOCKED /
  v3(c0)=0 neither passed nor failed" above): lead gate
  v3(c0)=0 FAILS at P* (primitive rows v3(c0)∈{1,2}), but
  S-centred Newton dominance closes the endgame disk:
  survivor centres x0=4,13,40,121,364 are (3^k−1)/2,
  converging 3-adically to S (W=2x+1=0, x=−1/2); exact
  valuation v3(F_α(P))=m=v3(W)≥1 for every endgame point,
  so F_α(P)≠0. No second prime, no MW sieve, no further
  subdisk refinement (drafts/coleman_probe_reconcile.md;
  subdisk §4 closer ranking superseded, congruence tables
  stand). Remaining C7 Coleman datum: ONE named primitive
  annihilator row α with A(2)=Σ α_j·2^j ≢ 0 (mod 3),
  consumable once Selmer s=1 lands.
- Coleman generalisation t=13/19 (Jason, 2026-12-19 11:42,
  Python/SymPy-verified his side; Hensel roots re-verified
  here in light Python): S-centred theorem transfers verbatim
  to C13 (g=12) and C19 (g=18), no new obstruction from
  genus, 2t−1, or 1/(2k+1) poles. Unique mod-3 root, Hensel
  simple Q3 root y(S): t=7 ≡2 (mod 27), 55487 (mod 3^12);
  t=13 ≡11 (mod 27), 448697 (mod 3^12); t=19 ≡20 (mod 27),
  467336 (mod 3^12). NOTE notation: these are roots of
  g_t=4R_{2t}−3=(2x+1)^2 (Jason's f_t), NOT repo f_t=R_{2t}−1;
  g_t'(y(S)) mod 9 = 1,7,4 resp., a 3-adic unit, so formal
  inversion gives all series coefficients in Z3 and leading
  term c_{α,0}≡2A(2) (mod 3) for t∈{7,13,19}. Same finite
  gate per curve: one primitive row α, A(2)≢0 (mod 3) ⇒
  v3(F_α(P))=m on whole endgame disk. Tail margin
  Δ_k(m)=2km−v3(2k+1)>0 for k,m≥1, min Δ_1=2m−1≥1.
  α↦A(2) mod 3 is one nonzero functional on F3^g;
  dim Ann ≥9 (C13, r≤3), ≥12 (C19, r≤6), so a passing row
  exists iff rank input lands — existence is not the datum,
  the exported row is. Lean certificate spec, four pieces:
  v3(g_t'(2))=0 (uniform t≡1 mod 3), coefficients in Z3 by
  formal inversion, margin lemma 2km≥v3(2k+1)+1, one exported
  primitive row passing A(2) mod 3≠0. Still owed on this
  machine (Sage/PARI not in Jason's sandbox): real D0 Coleman
  log at g=12,18 and α export per t; per-t unit-row check
  in progress Jason-side, results pending. p=7 Branch B
  audited and NOT adopted (multi-disk, slice evaporates,
  every unknown disk fails unit-c0; drafts/
  coleman_p7_branchB_audit.md) — MW-sieve auxiliary only.
- Valuation kill Lean CHECKED: h2_valuation_kill.lean
  EXIT:0, 5s (drafts/check_20261219_valuation_kill_v7.log)
  after fix sheet drafts/valuation_kill_fix.md (imports,
  Prime.dvd_of_dvd_pow form, ZMod.natCast_eq_zero_iff).
  Kills x≡4 (mod 9) lifts at y≡11,20 (mod 27) elementarily;
  survivor y≡2 (mod 81), jointly y≡164 (mod 324) — now
  subsumed by S-centred dominance, retained as elementary
  certificate / fallback shape for t=13/19 residues
  (38/47 mod 81, do not template t=7).
- Audits landed: μ-restriction (Sel^A does NOT bound rank,
  never quote as Selmer dim; Stoll cond1/2 on Sel^A + Σ3
  block pre-run; fake-Selmer naming collision flagged),
  nfdisc([f,listP]) half-right (maximal at listP only, only
  [2] worth running, behind sweep), Frobenius cache design
  (cache (M,forms) pair, key incl. prec/model/version),
  Branch A prime table (p=3 primary 3∤t, p=5 for 3∣t;
  t=20 backup p=5 Exact-3-shaped — moot if sweep lands).
- Queue unchanged at the head: C13 bnfcertify expires
  ~11:52 PST, pre-registered branch in drafts/cas_queue_next.md
  (expiry ⇒ record ">1h at deg 25, GRH-CONDITIONAL", Q1 C7
  Selmer export next, quotient certify Q4b after Q4, no
  extension, no silent flag upgrade). First Selmer run still
  pending. plan.md/README.md synced to Swarm 4–8 (6+3
  replacements applied); agents.md apply sheet drafted
  (drafts/agents_md_apply_1130.md), not yet applied.
  Everything uncommitted; nothing pushed/submitted. H2 OPEN.
```

## §2 In-place pointer corrections (apply with §1)

1. Sage/Coleman bullet: "Lead gate BLOCKED on method, not yet
   failed … v3(c0)=0 neither passed nor failed." → append
   "(Superseded 11:42: gate FAILED at P*, S-centred dominance
   closes disk; see update below.)" Do not delete the probe
   history.
2. Branch A bullet: "t=20 disc cofactor C70 composite unsplit
   (ECM gate, S not yet writable …)" → append "(ECM parked
   11:42 behind sweep gates G1–G3; see update below.)"
3. Class-group bullet: leave untouched until certify outcome
   known (~11:52); then record RESULT/EXIT + branch taken in
   the same turn, per cas_queue_next.md.

## §3 Do-not-write list

- Not "t=20/21 closed/knocked out": height corollary and
  certificate are designed, not checked; sweep log is
  exploratory.
- Not "C13/C19 Coleman done": gate shape transfers, but no
  D0 log, no exported α, no rank input yet on either curve.
- Not "A(2)≠0 row exists ⇒ gate passes": existence from
  dim Ann is not an exported primitive row.
- No unconditional C13/C19 h_K, no Selmer dim/cond1 claims:
  no Selmer matrix computed yet.
- Jason's f_t = repo g_t; never copy his f_t formulas into
  STATUS/Lean without the notation pin.

## Friction footer

- Trouble: STATUS went stale twice within the hour (lead-gate
  bullet, ECM-gate bullet) and the 11:37 status sheet was
  itself stale on arrival (sweep "not run", Coleman
  "unresolved") because main-agent results landed while it
  was being drafted. Jason's f_t/g_t collision is a repeat
  footer (valuation-kill, subdisk) = brief-template defect.
- Rule: gate/sweep results update STATUS same turn naming
  centre/parameter/row normalisation and exact integer bound
  + provenance; status sheets state the clock time and last
  STATUS section synced to, and main re-checks sweep/Coleman
  state at apply time, not draft time. External math claims
  get a notation pin (polynomial in desk coordinates) before
  transcription — here it changed f_t to g_t.
- Expected effect: no stale "neither passed nor failed"
  bullets surviving a resolved gate; append sheets apply
  without a correction pass.
