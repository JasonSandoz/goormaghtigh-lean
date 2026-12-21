# S1 / bridge wiring — remaining exact steps (2026-12-20, swarm69 3/10)

Scope: ONLY this file. No Lean/git/CAS run by author; nothing
committed/pushed/submitted. H2 open; nothing below closes a
curve, a branch, or H2. Authorities: `pronic_smallt_next.md`
(S1–S3), `pronic_exec_checklist.md`, `cond2_rollout_t4t5.md`
§1, `assembly_wiring_next.md` (W1–W8), `w1_assembly_prep2.md`,
`status_2217.md` (swarm68). Main runs every check below,
serialized, one Lean at a time, one heavy CAS at a time,
minimal Mathlib imports only, caps pre-registered and never
silently extended, missing RESULT = failure even on EXIT:0.

## 0. State correction first (read before staffing S1)

S1's screen is **already done and passed**; later sheets
regressed it to "owed". Do not re-run it, do not staff halving.

- `cond2_rollout_t4t5.md` §1 (swarm13): t4 cond2 vacuous,
  verified on v3 full-basis export. Evidence:
  `pari_20261220_t4_selmer_v3.log` RESULT `kerDim=1
  threshold=1 slack=0 kerDimUpper=1 cond1=1 certifyResult=1
  sigma_rank=9/9`; `kerSigmaDim=0` ⇒ rank σ=1;
  `sigmaD0=[0,0,0,0,0,0,1,0,1] ≠ 0`; verifier PASS
  (`t4_v3_verify.log`, 1 quadpair warning carried);
  isoUsed=depUsed=0. Hence im σ = {0,σ(d0)} = π₂(Γ), tag
  `im_eq_pi2Gamma`, exclusion set 2¹−2=0, q not computed.
  Unconditional (bnfcertify=1); quote v3, never v2.
- `pronic_smallt_next.md` S1 / `pronic_exec_checklist.md` S1
  ("cond2 not run; screen first") are stale on this point and
  are superseded by §1 below. Their ceilings still stand.
- What is genuinely remaining for S1 is **bridge fold-in only**:
  t4 has no theorem in `drafts/h2_stoll_cond2_bridge.lean`
  (68 theorems; cond2 theorems are C7/C13/t6/t8/t5/C19/t12/
  t14/t10/t11, grep-verified this draft, no t4/t9/t15–t18),
  and the generator hard-refuses it:
  `gen_cond2_bridge.py` raises `A1 t4: selmer-only (vacuous
  im_eq_pi2Gamma, no q export); bridge section awaits
  selmer-only vacuity emit design -- refusing`. The t4 spec
  already exists in the generator (`local_dim=9,
  expected_ker_dim=1, vacuity=True, emit_qset=False,
  grh=False`, ORDER last). Never hand-add t4 to the bridge.

## 1. S1 remaining — t4 selmer-only vacuity emit (exact)

1. **Design the selmer-only emit path** in
   `gen_cond2_bridge.py` (the named blocker): a `--t4-selmer`
   input with no q export emits exactly the C7-shaped section
   — `sigmaCols4`/`sigmaD0_4`/`zero9` data from
   `t4_selmer_fast_v3.json` (sha-pinned in log) plus
   `theorem cond2_t4_im_eq_pi2Gamma :
   (allCoeffs 1).map (combo sigmaCols4) = [zero9, sigmaD0_4]
   ∧ sigmaD0_4 ≠ zero9 := by decide +kernel`
   (mirror `cond2_c7_im_eq_pi2Gamma` :1216). No qSet, no
   excluded theorem (exclusion set is empty), header claim
   note: vacuous/unconditional/quadpair warning/S1a–S1c +
   Coleman labelled, t4 slice of `closed_small_t` only.
   Keep the A1 refuse for any `--t4` q-export argument;
   refuse-to-emit on kerDim≠1, kerSigmaDim≠0, sigmaD0=0,
   certify≠1, iso/dep≠0 (spec fields already pin these).
2. **Emit + `--check` byte-identical**, generator RESULT line
   quoted verbatim; theorem count 68→69 expected, diff
   confined to the t4 section + header.
3. **Serialized Lean check** (main, mem gate per §3): EXIT:0
   + axioms scratch (none/propext only, as bridge68) +
   pre-registered binding-labelled mutations (flip one
   sigmaCols4 bit; sigmaD0_4→zero9), quoted per-mutation,
   never bare "mutations EXIT:1".
4. **Docs fold same turn as EXIT:0** (STATUS/plan/README/
   OBLIGATIONS): S1 screen+fold-in done, supersede the stale
   S1 wording in `pronic_smallt_next.md` in place. Ceiling
   verbatim: cond2 vacuity closes no curve; `closed_small_t`
   field untouched (t3/t5/Coleman still gate it, §2 W5).

## 2. Bridge wiring remaining (BridgeInputs, 10 fields)

`h2_spectral_bridge_full.lean` `BridgeInputs` :3037 still has
all 10 fields (grep/read this draft): `hg`,
`closed_small_assembly`, `pronic_large_t`, `closed_mod4`,
`closed_small_t`, `prime_factor`,
`exists_prime_two_mod_three`, `curve_A` (t∈[6,19]),
`curve_B` (t∈{7,13,19}), `curve_B_small`; `no_rawSol` also
takes `ht6`. No W1 log exists yet. A field is deleted only in
the same checked edit that supplies its replacement; restate
to explicit remaining-set, never a smaller interval that
re-includes a discharged slice. Order per
`assembly_wiring_next.md` §2, exact gates there; summary:

- **W1 (next, cheapest):** glue closure copy (16 decls, do
  not import `h2_bridge_glue`) → Check A; delete
  `prime_factor`/`exists_prime_two_mod_three` + 3 `ht6` args
  (incl. in-body `have ht6'` fix in `branchB_t_mem`) →
  Check B, fields 10→8; axioms Check C; mutations Check D.
  Full card: `w1_assembly_prep2.md` §3. Blocker is the mem
  gate decision (§3), not the edit.
- **W2 `closed_mod4`:** olean pre-build sha-pinned,
  scratch-import fail-fast, repunit defeq budgeted one
  `show`/`unfold` (not defeq = stop, never copy the
  1967-line proof in); glue lemma, delete field, 8→7;
  strip `#print axioms` only in any LTS copy.
- **W3 `closed_small_assembly`:** hensel rename (P1) →
  dependency oleans topo/sha-pinned → generate
  `h2_closed_small_assembly.lean` (still absent; 970/970 is
  script-only, not Lean evidence) → standalone EXIT:0
  (323-case cost unknown, cap pre-registered) → only then
  bridge import + field delete + single canonical
  `pronic19`, 7→6.
- **W4 `pronic_large_t`:** P1→P2 general-k (38 patterns) →
  P4 u-order lemma + one-split format gate before bulk 44
  certs → P5 4 collapse survivors (380,5),(552,8),(600,8),
  (1892,11) + even-t routing → delete field at use site,
  6→5. Never BHV (`BHVOddLehmerHyp` false, Q=0); P3 BHV
  Q≠0 repair is hygiene only, route never consumes it.
- **W5 `closed_small_t` (t∈{3,4,5}, y>2000, 4∣y):** shrink
  per slice only on checked assembly — t5 first (cond2=1 in
  bridge, Coleman p5 export owed, second kernel vector
  UNIDENTIFIED, never d3), t4 after §1 fold-in + Coleman,
  t3 last (S2: probe cap300s → schema-v2 export/verifier
  `--allow-over-threshold` → rank-1 p=13 Coleman, α₀-unit/
  c_e gate never j0; certify toy2 `cert=1 clgp=1 fu=2`,
  slack=−1 expected). t=2 leaf explicit, never absorbed.
  Field deleted only when t3 lands (S3).
- **W6 `curve_A`/`curve_B`:** one slice per landing, t8
  promotion first (unconditional), C7 calibration second;
  at first discharge restate `curve_A` interval→explicit
  remaining set (pick Finset or disjunction once), remove
  one `curve_B` disjunct per slice. Labels travel: GRH
  everywhere except C7/t6/t8, C13 not certificate-grade,
  C19 kerDimUpper=7, t9 cond1=0 defect, t15 fork and
  t16–t18 cond2 (`cond2_queue_t15_t18.md`) via own sheets.
  Cond2 bridge fold-ins still owed for t9 (blocked, cond1)
  and t15/t16/t17/t18 (no cond2 RESULT yet) before their
  slices can enter W6 at all. Finite/cond2 rows alone
  discharge no field; Stage-1 ≠ true-annihilator.
- **W7 `curve_B_small`:** route decision (main/Jason,
  recorded pre-launch) after W6 Branch B slice costs:
  (a) frontier finite check to y≲3641, or (b) sharper tail
  from `curve_B`. Field verbatim until then.
- **W8 `hg` + constructor (last):** supplied upstream
  (`global_of_spectral`), never proved in bridge; when
  fields reach {`hg`} (+ labelled remainders only if Jason
  accepts conditional), constructor + leaf theorem +
  axioms (standard three, no sorryAx/ofReduceBool), strip
  `#` from submission copy; LTS B1/B2/C1/C2 + R3 H1–H4
  tracked separately; submission needs Jason approval.
- **S1a/S1b/S1c theory labels** (Stoll Thm 2.1 σ
  identification / Q-constancy Cor 3.2 / Coleman assembly)
  remain labelled on every cond2 slice above; no wiring
  step in W1–W8 discharges them, and δ_class is still
  unbounded everywhere (immunity dead, swarm67/68), so GRH
  labels do not move from wiring.

## 3. Gates / ceilings (every step)

- Mem: pinned `reqFree=300Mi` with bare-PASS-under-load =
  defer rider; Class-M adequacy unproven (successful
  Mathlib-importing checks launched 1.9–3.8 GiB); Class-M
  1024MiB+SwapFree split not approved — main/Jason gate
  call recorded in log header, never silently reinterpreted
  or lowered. Lean log header: exact `~/.elan/bin/lean`,
  lean_path + sha + MemAvailable + reqFree verdict.
- One variable per serialized check; stop on first
  non-EXIT:0; docs updated same turn as EXIT:0, never
  before; no estimate bump from wiring/screen alone.
- Quotable whole until a field deletes: "BridgeInputs 10
  fields labelled, W1–W8 owed; S1 t4 vacuity verified,
  bridge fold-in owed". Script coverage, verifier PASS,
  certify=1, cond2=1 each close nothing alone. Nothing
  committed/pushed/submitted without Jason approval.

## Friction footer

- Trouble: S1 state regressed across sheets — swarm13
  verified t4 vacuity, swarm56/58 sheets re-listed the
  screen as owed, so a brief paraphrasing the newest sheet
  staffs a finished screen (or worse, a halving slot) while
  the actual blocker, the generator's selmer-only emit
  design, sat unnamed in a refuse string.
- Rule: when a later sheet restates an earlier gate, it
  must cite the RESULT/log that discharged it or explicitly
  supersede with reason; a refuse-to-emit message naming
  missing design is a queue item and gets copied into the
  routing sheet verbatim, not paraphrased as "screen owed".
- Expected effect: S1 becomes one generator-design slot +
  one serialized check (68→69 theorems) instead of a
  phantom CAS screen; W1 remains the only ungated wiring
  step and its mem-gate decision stays visible as the
  binding blocker.
