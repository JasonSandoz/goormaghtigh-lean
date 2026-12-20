# STATUS append sheet — 2026-12-19 ~11:37 PST

Apply: append the block in §1 verbatim to the end of `STATUS.md`
(after current line 375, the Swarm 4–8 section). It supersedes two
stale claims in that section, which should be corrected in place at
the same time (§2). Nothing below claims a curve closed, a Selmer
dimension, a Coleman gate passed, or a sweep run. Everything
uncommitted; H2 OPEN.

## 1. Exact append

```markdown
- Audits 2026-12-19 ~11:30–11:37 PST (Jason suggestions, all
  audit-before-use; drafts named, none is a result yet):
  - Spectral Branch A p=3 (drafts/spectral_branchA_p3_audit.md):
    p=3 already Active at full depth m=t·v3(y) on y≡0 (mod 12);
    no missing factor of two, no t=18/20/21 knockout available
    spectrally (F(17),F(18)<0, so no constants/q exclude them).
    Cheap win: Branch-A constant 2.35→2.02 from existing rounded
    inputs (≈1.79 exact accounting), giving height bounds only:
    t=19 log y≤30.6 (Branch A; Branch B keeps log y<36),
    t=20 log y≤14.37 (y≤1.7×10^6), t=21 log y≤9.42
    (y≤1.3×10^4); t=22 Branch A would close from the constant
    alone (finite check redundant, already closed). Corollary
    NOT yet landed/checked in Lean — until it is, these bounds
    are audit arithmetic, not usable hypotheses.
  - t=20/t=21 finite-sweep bypass (Jason 11:37 PST, counts
    arithmetic-verified, sweep NOT run): if the C=2.02 bounds
    land, Branch A t=20 needs only y≤1.7×10^6 with y≡0 (mod 12)
    plus q≡2 (mod 3) sieve (q=5 forces y≡0 mod 60, q=11 leaves
    y≡0,1 mod 11): 5,151 candidates total (5,144 with y>2000).
    t=21: y≤1.3×10^4, y≡0 (mod 12): ~1,083 candidates (917 with
    y>2000). This bypasses C70 ECM (t=20) and deg-41 bnfinit
    (t=21) entirely. Gates before either t is called closed:
    (i) C=2.02 corollary checked in Lean, (ii) q-sieve rules
    sourced/proved in-repo (currently Jason-stated, no repo
    lemma cited), (iii) sweep script + certificate checked,
    (iv) y≤2000 overlap discharged by assembly, not assumed.
    ECM/bnfinit for t=20/21 deprioritised behind this route,
    not cancelled until (i)–(iii) pass.
  - C7 Coleman p=3 conflict — UNRESOLVED, do not cite either
    side as closing C7. Lead gate FAILS at P* (all primitive
    rows v3(c0)∈{1,2}; drafts/coleman_ramified_disk_route.md);
    x≡1,7 (mod 9) excluded, x≡4 (mod 9) survives, forcing
    y≡164 (mod 324) (valuation filter verified; notation pin:
    81∣g7=4R14−3, not 81∣f7). Two probes then disagree:
    (a) S-centred Newton dominance (drafts/
    newton_dominance_audit.md): unit-b0 rows give
    v3(Fα(P))=m exactly on whole endgame disk — would close
    C7 rank-1 with no subdisk refinement;
    (b) subdisk refinement (drafts/coleman_subdisk_c7.md):
    dominance kills all but one class per level, sole survivor
    x≡364 (mod 729), y≡83 (mod 729), min v3(c0)=6=k —
    simple-zero signature, refinement isolates, never excludes.
    Both cannot be right as stated. First reconciliation step
    (Jason 11:37 PST): compare local parameter at S (exact
    uniformizer w=W vs x−x(S)) and primitive row normalisation
    across both probes before any further subdisk work; also
    pin annihilator row by name and tail integrality. Per-t:
    surviving residues differ (t=13: y≡38, t=19: y≡47 mod 81;
    drafts/coleman_subdisk_general_t.md) — never template t=7
    classes. p=7 switch fallback only (multi-disk, abandons
    mod-36 congruence; audit draft pending). Branch A prime
    table: p=3 primary 3∤t, p=5 multi-disk 3∣t, t=20 backup
    p=5 Exact-3-shaped, p=7 bad at t=16 (drafts/
    branchA_prime_choice_table.md). Frobenius cache: reuse one
    HK object per (t,p,prec) first; matrix-only disk cache
    insufficient (needs forms); prec=10 default (drafts/
    frobenius_cache_design.md).
  - Slice-restricted μ2,μ3 (drafts/selmer_mu_restriction.md,
    drafts/bruin_stoll_fake_selmer.md): restricted kernel
    Sel^A does NOT bound rank — dim Sel^A≤t−3 is not an
    Exact-3 pass and must never be quoted as a Selmer
    dimension. What it buys: Stoll cond1/cond2 need testing
    only on Sel^A (labelled bridge, proof-adaptation of Stoll
    Thm 2.1); v=2 gain exact/free, v=3 gain per-t and must be
    certified complete; Σ3 block to add to exporters pre-run.
    Naming collision: repo Sel_fake (S-unit subgroup) ≠
    Bruin–Stoll fake Selmer set (two-covers); Lean field name
    slice_fake_selmer, never bare fake_selmer. Marginal
    ker=t−2 spend order: restriction → Stoll on Sel^A →
    parity generator search → two-cover/CT last.
  - t=20 nfdisc([g,listP]) (drafts/t20_nfdisc_listp.md): half
    right — maximal at listP only, no d_K/index/global cert
    (nfcertify is where C70 re-enters); only listP=[2] worth
    running, partial nf untrusted for global routines, Selmer
    still blocked on C70. Now behind the finite-sweep route.
  - CAS queue (drafts/cas_queue_next.md): C13 bnfcertify
    expiry ~11:52 PST pre-registered — timeout = record
    ">1h at deg 25, GRH-CONDITIONAL", do not extend/block;
    next Q1 C7 Selmer export, quotient certify Q4b after Q4.
    First Selmer run still pending; no Selmer matrix/cond1
    exists yet at any t.
  - Lean/docs: valuation-kill draft FAILED check 2026-12-19
    (unknown tactic/constant; drafts/
    check_20261219_valuation_kill.log), fix queued — do not
    cite as checked. plan.md/README.md synced to STATUS
    Swarm 4–8 + lead-gate result (6+3 replacements applied,
    drafts/plan_readme_update_1130.md). agents.md rule sheet
    drafted, not yet applied (drafts/agents_md_apply_1130.md).
    Subdisk bridge amendment designed (drafts/
    coleman_p3_bridge_subdisk_amend.md): dominance form
    replaces uninstantiable ¬3∣c0 lead_spec; hold application
    until Coleman conflict reconciled (S-centred series may
    re-pin the bridge instead).
```

## 2. In-place corrections to make with the append

1. Swarm 4–8 Sage bullet: "`v3(c0)=0` neither passed nor failed"
   is stale — lead gate FAILED at P* (rows v3(c0)∈{1,2}); replace
   with pointer to the append's Coleman bullet.
2. Swarm 4–8 Branch A bullet: "t=20 disc cofactor C70 … ECM gate"
   and symbolic-c3 list — add pointer: t=20/21 finite-sweep route
   now primary pending gates (i)–(iii); ECM deprioritised.
3. Do not edit the C13 certify bullet until the ~11:52 outcome is
   known; then record RESULT/EXIT verbatim same turn per
   `drafts/cas_queue_next.md`.

## 3. Do-not-write list

- No "t=20/21 closed/bypassed" — route + counts only, sweep not run.
- No "C7 Coleman closes rank-1" and no "surviving class exists" —
  conflict unresolved until parameter/row-normalisation comparison.
- No Sel^A dimension quoted as Selmer/rank bound.
- No unconditional C13/C19 h_K; no Selmer matrix/cond1 claim.
- Height bounds always labelled "C=2.02 audit arithmetic, corollary
  not yet landed" until the Lean check passes.

## Friction footer

- Trouble: STATUS Swarm 4–8 went stale within the hour (lead gate
  "neither passed nor failed" after it had failed), and two Coleman
  probes landed with incompatible headlines and no shared
  parameter/row pin, forcing this sheet to carry a conflict instead
  of a result. Sweep counts also arrived before the q-sieve lemma
  had a repo source.
- Rule: gate/probe results update STATUS same turn with centre,
  local parameter, and row normalisation named; any count quoted
  in STATUS names its bound's provenance (landed corollary vs audit
  arithmetic) and the lemma source for every sieve rule used.
  Expected effect: no stale gate claims, probe conflicts detected
  at write time, counts never read as closures.
