/-
  H2 Stoll cond1/cond2 finite layer, curves C7, C13, t6, t8, t5, C19, t12, t14, t10, t11, t4 + enlarged-Gamma rows C13, t15.
  Stage I of drafts/lean_cond2_wiring_plan.md (§3, §5 step 1), extended per
  drafts/cond2_bridge_t6t8_design.md: standalone finite checks only.
  NO bridge edit: `curve_B` in h2_spectral_bridge_full.lean is
  unchanged and still open modulo the labelled S1a/S1c identification
  (+ S1b and GRH at C13/C19/t12/t14/t10/t11, iso row at C19) and Coleman
  shape/vanishes. Nothing here
  closes C7, C13, t6, t8, t5, C19, t12, t14, t10, t11, t4.

  GENERATED FILE — do not hand-edit the Bool lists below.
  Generator: drafts/gen_cond2_bridge.py (persisted; refuse-to-emit
  assertions A1–A6 of cond2_bridge_t6t8_design.md §3, incl. the
  full-kernel s = kerDim gate and a Python simulation of every
  emitted theorem; --check regenerates and diffs). Inputs:
  - C7 q export: drafts/stoll_q_c7_export.json
  - C13 q export: drafts/stoll_q_c13_export.json
  - t6 q export: drafts/stoll_q_t6_export.json
    t6 Selmer:   drafts/t6_selmer_fast_v3.json
  - t8 q export: drafts/stoll_q_t8_export.json
    t8 Selmer:   drafts/t8_selmer_fast_v3.json
  - t5 q export: drafts/stoll_q_t5_export.json
    t5 Selmer:   drafts/t5_selmer_fast_v3.json
  - C19 q export: drafts/stoll_q_c19_export.json
    C19 Selmer:   drafts/c19_selmer_export.json
  - t12 q export: drafts/stoll_q_t12_export.json
    t12 Selmer:   drafts/t12_selmer_fast_v3.json
  - t14 q export: drafts/stoll_q_t14_export.json
    t14 Selmer:   drafts/t14_selmer_fast_v3.json
  - t10 q export: drafts/stoll_q_t10_export.json
    t10 Selmer:   drafts/t10_selmer_fast_v3.json
  - t11 q export: drafts/stoll_q_t11_export.json
    t11 Selmer:   drafts/t11_selmer_fast_v3.json
  - t4 Selmer only (no q export; vacuity): drafts/t4_selmer_fast_v3.json
  - C13-enlarged Selmer: drafts/c13_selmer_export.json
    C13-enlarged orbit verifier artefact: drafts/swarm105_orbit_cond2_verify.json
  - t15-enlarged Selmer: drafts/t15_selmer_fast_v3.json
    t15-enlarged orbit verifier artefact: drafts/swarm105_orbit_cond2_verify.json
  sigmaCols = transpose of sigma.sigmaMatrix (row-major localDim × s
  in JSON, columns here so colspace enumeration is a fold);
  sigmaD0 = sigma.sigmaD0; pi2Gamma = sigma.pi2Gamma; qSet = Y in
  export order (C7's validation-only Y is deliberately not
  transcribed, see below); testLabels = header.testLabels.
  Regeneration from the same JSON must be byte-identical.

  Frozen inputs:
  - C7 export sha256  = b8e14a1b2bda2cc58ced16288846b0c02fc3fd9bad7fb0cd7623e00752e656f3
    selmer_json_sha256 = 8f82d4382b4fd134f16378d46fcfe49f03be11dbf7b811dc24f8b131f1b0303e (Selmer file not passed to generator; pin transcribed, not re-verified)
    N_pair = [90, 100], tag = q_computed_validation, GRH = false, branch = B, disk = 4 mod 8, depth = 1, |Y| = 4,
    constancy_at_mod = 8, partition_used = None, s = kerDim = 1, d0Coords = [1],
    code_hash = a88af702b66ddcff386dd613c0a761abd54c22cbd653f6ea9b29a8050c6f67fd
  - C13 export sha256  = c2b3d040cc1e818aa483c22c2e8073777bcfe346b996c5ccb5e5c86275ea1aa3
    selmer_json_sha256 = b7140d9146aeb5c4212e2a4f5d2faf2af98e95d38ef09ae69006192fafd5967e (Selmer file not passed to generator; pin transcribed, not re-verified)
    N_pair = [170, 180], tag = q_computed, GRH = true, branch = B, disk = 4 mod 8, depth = 1, |Y| = 4,
    constancy_at_mod = 8, partition_used = None, s = kerDim = 2, d0Coords = [1, 1],
    code_hash = a88af702b66ddcff386dd613c0a761abd54c22cbd653f6ea9b29a8050c6f67fd
  - t6 export sha256  = 9a4964c42f8fc78d2288681e4cfe5300e2f89d3cf92045d7b3608fb8802a3144
    selmer_json_sha256 = b1567fed29fb2a190903ba299c8d5ad651b07043438e6aaaace05777a3f8f4b6
    N_pair = [610, 620], tag = q_computed, GRH = false, branch = A, disk = 0 mod 4, depth = 4, |Y| = 4,
    constancy_at_mod = 4, partition_used = None, s = kerDim = 3, d0Coords = [1, 1, 0],
    code_hash = b9975b8639c1be4ce968cb37b1d9c50de99abd98f5a9d50781fbc118bfe63c81, depUsed = 1, isoUsed = 0, certifyMode/Result = 2/1 (drafts/pari_20261219_t6_certify.log)
  - t8 export sha256  = fca3a3c117652881d3ad82b1a43252afd7316bc7d0cc6b8786a7cc8635c57fb9
    selmer_json_sha256 = 24c656263ccf59b92d39ab6b445c33f369e1548bf5567e4ad72a99f17de5f781
    N_pair = [1280, 1290], tag = q_computed, GRH = false, branch = A, disk = 0 mod 4, depth = 4, |Y| = 4,
    constancy_at_mod = 4, partition_used = None, s = kerDim = 3, d0Coords = [1, 0, 1],
    code_hash = 82e9b5ec2851432616694f10a9c9dd0a21fc7c1c411751a17dca303e3390e7bd, depUsed = 0, isoUsed = 0, certifyMode/Result = 2/1 (drafts/pari_20261219_t8_certify.log)
  - t5 export sha256  = ca5704858827b89aedcab00f8106fb9e7607de0cac340538925693f82a11b2c6
    selmer_json_sha256 = 61e4235805c28d1de01e2512356f32f813f8b04a0e02e02e9b6ff637712c154b
    N_pair = [900, 910], tag = q_computed, GRH = false, branch = zone3, disk = 0 mod 4, depth = 4, |Y| = 4,
    constancy_at_mod = 4, partition_used = None, s = kerDim = 2, d0Coords = [0, 1],
    code_hash = 82e9b5ec2851432616694f10a9c9dd0a21fc7c1c411751a17dca303e3390e7bd, depUsed = 0, isoUsed = 0, certifyMode/Result = 2/1 (drafts/pari_20261219_t5_certify.log)
    scope: zone3 / closed_small_t slice only (y>2000, 4|y),
    reps 4,8,12,16,20,24,28,32; not all-y h_zone3_t5
  - C19 export sha256  = 362d96ad40d93ed328517e0140c2a65611fae00a3997c097f0b48f98e6c542a2
    selmer_json_sha256 = af8a79385febcfdfe73fe8e2eebe74fed14ee5752e2b0828554928c2b70c3286
    N_pair = [200, 210], tag = q_computed, GRH = true, branch = B, disk = 4 mod 8, depth = 1, |Y| = 4,
    constancy_at_mod = 8, partition_used = None, s = kerDim = 6, d0Coords = [1, 0, 1, 0, 0, 0],
    code_hash = 82e9b5ec2851432616694f10a9c9dd0a21fc7c1c411751a17dca303e3390e7bd, depUsed = 0, isoUsed = 1, certifyMode/Result = 0/0
    kerDimUpper = 7, kerDimNoIsoRows = 6
  - t12 export sha256  = ea180a414e656d147a348dadd6bc006cef05808541d5f126d7d5a7006b8e40f1
    selmer_json_sha256 = b5efe3fdce4bffca7ee11592c438222ec41a0c42123e195261d9915a1c21fb01
    N_pair = [1970, 1980], tag = q_computed, GRH = true, branch = A, disk = 0 mod 4, depth = 4, |Y| = 4,
    constancy_at_mod = 4, partition_used = None, s = kerDim = 7, d0Coords = [0, 0, 0, 1, 0, 1, 0],
    code_hash = 5aacec3dc7600403d1a9bea6e8dc61b61d883af1568629fea246033e3f21a7f9, depUsed = 0, isoUsed = 0, certifyMode/Result = 0/0
  - t14 export sha256  = 44ae54628ee412b43aa3d2c1ca1ec646fa4209c4d85b1519a830968c244f1362
    selmer_json_sha256 = c98391f18d8e17e0efadddb762c130e90aa94416f91835960955a7a854dc022a
    N_pair = [2510, 2520], tag = q_computed, GRH = true, branch = A, disk = 0 mod 4, depth = 4, |Y| = 4,
    constancy_at_mod = 4, partition_used = None, s = kerDim = 6, d0Coords = [0, 1, 1, 0, 0, 0],
    code_hash = 5aacec3dc7600403d1a9bea6e8dc61b61d883af1568629fea246033e3f21a7f9, depUsed = 0, isoUsed = 0, certifyMode/Result = 0/0
  - t10 export sha256  = e432f263bcbc2761ab3c048a30ff46aa803100a03751a60b799560e715d6a2e2
    selmer_json_sha256 = 339fa5af1a06b6b8608247f92d487afccbc076dedcc5f070a57484aa078ccdaf
    N_pair = [1340, 1350], tag = q_computed, GRH = true, branch = A, disk = 0 mod 4, depth = 4, |Y| = 4,
    constancy_at_mod = 4, partition_used = None, s = kerDim = 2, d0Coords = [1, 1],
    code_hash = 82e9b5ec2851432616694f10a9c9dd0a21fc7c1c411751a17dca303e3390e7bd, depUsed = 0, isoUsed = 0, certifyMode/Result = 0/0
  - t11 export sha256  = e0eef35bcf5a4972cfcc9a1d22f426901f78cd44f5009f34dc1a931684314bde
    selmer_json_sha256 = dc21cc7ac8979ef301b30c9f324f7c2441ebd6c2517b4b7ba121d596dc66bc28
    N_pair = [4030, 4040], tag = q_computed, GRH = true, branch = A, disk = 0 mod 4, depth = 4, |Y| = 4,
    constancy_at_mod = 4, partition_used = None, s = kerDim = 4, d0Coords = [1, 0, 1, 0],
    code_hash = 5aacec3dc7600403d1a9bea6e8dc61b61d883af1568629fea246033e3f21a7f9, depUsed = 0, isoUsed = 0, certifyMode/Result = 0/0
  - t4 selmer_json_sha256 = 5303c3648271689ef1898e58d3cc6925d41cf0dc41c548624c6a8ed55b3e8818 (spec-pinned),
    tag = im_eq_pi2Gamma, GRH = false, branch = zone3,
    s = kerDim = 1, d0Coords = [1],
    depUsed = 0, isoUsed = 0, certifyMode/Result = 2/1 (drafts/pari_20261219_t4_certify2.log),
    scope: zone3 / closed_small_t slice only; cond2 vacuous, q not computed, S1b n/a
  - C13-enlarged selmer_json_sha256 = b7140d9146aeb5c4212e2a4f5d2faf2af98e95d38ef09ae69006192fafd5967e (passed in, pin checked),
    orbit verifier artefact sha256 = fc476b7bc7dbe25ff08b2fbafa4d11556e35e016e1d72edfb20bb132fa2b87c9 (drafts/swarm105_orbit_cond2_verify.json; independent verifier
    drafts/swarm105_orbit_cond2_verify.py, mutations_rejected = 46),
    tag = im_eq_pi2Gamma_enlarged, q_computed = 0 (no q export,
    no qSet def; generator refuses a supplied qSet — S1b not
    applicable), GRH = true, isoUsed = 0, certifyResult = 0,
    kerDim = kerDimUpper = 2, kerSigmaDim = 0, Stage-1 not
    true-annihilator, S1a/S1c labelled obligations outside this file.
    Nothing here closes C13. basis = ['D0', 'D5'],
    basis coords = [[1, 1], [1, 0]], d0Coords = [1, 1],
    omittedModelBadPrimes = [269], branch = B, localDim = 27.
    omittedModelBadPrimes = [269] — completeness
    debt stands; if discharge finds dim Sel = 3 this row is void until
    recomputed. Second cond2 route beside landed q_computed row
    cond2_c13 (primary until main decides otherwise); this row deletes
    nothing already landed. Reuses sigmaCols13/sigmaD0_13/zero27.
  - t15-enlarged selmer_json_sha256 = ab73496125d116a0eee7b9d2da5c62e952fbc0bd84cc0cb8538ac112fcbbd2c3 (passed in, pin checked),
    orbit verifier artefact sha256 = fc476b7bc7dbe25ff08b2fbafa4d11556e35e016e1d72edfb20bb132fa2b87c9 (drafts/swarm105_orbit_cond2_verify.json; independent verifier
    drafts/swarm105_orbit_cond2_verify.py, mutations_rejected = 46),
    tag = im_eq_pi2Gamma_enlarged, q_computed = 0 (no q export,
    no qSet def; generator refuses a supplied qSet — S1b not
    applicable), GRH = true, isoUsed = 0, certifyResult = 0,
    kerDim = kerDimUpper = 5, kerSigmaDim = 0, Stage-1 not
    true-annihilator, S1a/S1c labelled obligations outside this file.
    Nothing here closes t15. basis = ['D0', 'D3', 'D6', 'D9', 'D15'],
    basis coords = [[0, 1, 1, 1, 1], [0, 1, 1, 1, 0], [1, 0, 0, 0, 0], [0, 0, 0, 1, 1], [0, 0, 1, 0, 0]], d0Coords = [0, 1, 1, 1, 1],
    omittedModelBadPrimes = [], branch = A, localDim = 31.
    cond2 halving fork retired for cond2 (swarm103); do not quote the subset-diag
    EXIT:4 as cond2 evidence either way.

  GENERATOR WARNINGS (flagged, not silently absorbed):
  - C7: no Selmer file passed; d0Coords derived as the unique preimage of sigmaD0 and s = kerDim checked only against the frozen spec (1)
  - C13: no Selmer file passed; d0Coords derived as the unique preimage of sigmaD0 and s = kerDim checked only against the frozen spec (2)
  - t6: header.grh=null (driver GRH=unknown) accepted only because passed Selmer certifyResult=1; GRH-free status is sourced to Selmer certify, not the q header
  - t6: imSigmaBasis is an RREF basis, not the sigma columns; span equality rank=s verified, bridge enumerates im(sigma) from sigmaMatrix columns
  - t8: header.grh=null (driver GRH=unknown) accepted only because passed Selmer certifyResult=1; GRH-free status is sourced to Selmer certify, not the q header
  - t8: imSigmaBasis is an RREF basis, not the sigma columns; span equality rank=s verified, bridge enumerates im(sigma) from sigmaMatrix columns
  - t5: header.grh=null (driver GRH=unknown) accepted only because passed Selmer certifyResult=1; GRH-free status is sourced to Selmer certify, not the q header
  - C19: imSigmaBasis is an RREF basis, not the sigma columns; span equality rank=s verified, bridge enumerates im(sigma) from sigmaMatrix columns
  - t12: imSigmaBasis is an RREF basis, not the sigma columns; span equality rank=s verified, bridge enumerates im(sigma) from sigmaMatrix columns
  - t14: imSigmaBasis is an RREF basis, not the sigma columns; span equality rank=s verified, bridge enumerates im(sigma) from sigmaMatrix columns
  - t10: imSigmaBasis is an RREF basis, not the sigma columns; span equality rank=s verified, bridge enumerates im(sigma) from sigmaMatrix columns
  - t11: imSigmaBasis is an RREF basis, not the sigma columns; span equality rank=s verified, bridge enumerates im(sigma) from sigmaMatrix columns

  PENDING GATES — read before citing this file:
  1. C13 half DISCHARGED: independent stoll_q_verifier PASS
     on record (drafts/stoll_q_c13_verify_20261220.log, ok=1,
     self-test PASS drafts/stoll_q_verifier_selftest_c13_20261220.log);
     this generator does not assert it. C7 half DISCHARGED:
     stoll_q_verifier PASS on record (drafts/stoll_q_c7_verify_
     20261220.log, ok=1; self-test PASS; mutations M1-M4 EXIT:1
     binding=sigmaMatrix/sigmaD0/testLabels/selmerSha256,
     drafts/stoll_q_c7_mutations_20261220.log). Validation-only
     corroboration: vacuity route remains the C7 proof, S1b n/a.
  2. C13 Selmer verifier adjudicated: generic verifier default
     mode PASS, 0 errors / 4 warnings (drafts/c13_selmer_verify_
     20261220.log). Ceilings survive: GRH-ambient, [269] omitted-
     model-bad-prime completeness debt (do NOT gate on --canonical;
     canonical FAIL is that known debt), exporter-asserted quadpair/
     divpoly certs, Stage-1 not true-annihilator; C13 rows must not
     shrink `curve_B` on these logs alone.
  3. t6/t8: stoll_q_verifier.py PASS (Slot V) is not asserted by
     this generator and must be on record before either curve
     is quoted as cond2 PASS; S1a/S1b/S1c + Coleman assembly
     remain labelled obligations. t6 depUsed = 1 must be quoted
     with every t6 claim; both curves GRH-free (bnfcertify=1).
  4. t5: stoll_q_verifier PASS on record (drafts/stoll_q_t5_verify.log,
     ok=1, binds export sha256 ca570485...2c6); this generator does
     not assert it. zone3/closed_small_t slice only (y>2000, 4|y),
     disk y = 0 mod 4, reps 4,8,...,32; not all-y h_zone3_t5.
     Second kernel vector UNIDENTIFIED (d0Coords=[0, 1]; never
     label d3). isoUsed=0, depUsed=0, GRH-free via certify 2/1
     (drafts/pari_20261219_t5_certify.log), header.grh=null;
     quadpair warning carried; S1a/S1b/S1c + Coleman labelled.
  5. C19: stoll_q_verifier PASS on record (drafts/stoll_q_c19_verify.log,
     ok=1, export sha256 362d96ad...542a2); this generator does
     not assert it, and it must be on record before C19 is quoted
     as cond2 PASS. GRH + ALGEBRAIC-B2a iso row (isoUsed=1,
     kerDimUpper=7 -- quote 7, never bare kerDim=6) + S1a/S1b/S1c +
     Coleman remain labelled; depth=1, |Y|=4, N=200/210,
     constancy mod8, disk 4 mod 8, reps [4,12,20,28].
  6. t12: stoll_q_verifier PASS on record (drafts/stoll_q_t12_prod_v7_verify_20261220.log);
     this generator does not assert it. GRH=true / certify 0/0 owed;
     quotable under amended gate, benign sqrt-Newton sawtooth (drafts/t12_loss_shift_reconcile.md); exact-loss gate NOT met as written;
     S1a/S1b/S1c + Coleman labelled.
  7. t14: stoll_q_verifier PASS on record (drafts/stoll_q_t14_prod_v7_verify_20261220.log);
     this generator does not assert it. GRH=true / certify 0/0 owed;
     quotable under benign tolerance; Stage-1 not true-annihilator;
     S1a/S1b/S1c + Coleman labelled.
  8. t10: stoll_q_verifier PASS on record (drafts/stoll_q_t10_verify.log);
     this generator does not assert it. GRH=true / certify 0/0 owed;
     Stage-1 not true-annihilator; prod claimed at N=1340/1350 (diag-to-prod benign loss shift precedent, drafts/t12_loss_shift_reconcile.md);
     S1a/S1b/S1c + Coleman labelled.
  9. t11: stoll_q_verifier PASS on record (drafts/stoll_q_t11_prod_v7_verify_20261220.log);
     this generator does not assert it. GRH=true / certify 0/0 owed;
     quotable under benign tolerance (Lmax=3957); Stage-1 not true-annihilator;
     S1a/S1b/S1c + Coleman labelled.
  10. t4: Selmer verifier PASS on record (drafts/t4_v3_verify.log,
     0 errors / 1 quadpair warning -- warning carried in every
     t4 claim); this generator does not assert it. Unconditional
     (certify 2/1, isoUsed = depUsed = 0); zone3 /
     closed_small_t slice only; S1a/S1c + Coleman labelled;
     closes nothing.
  11. Enlarged C13/t15: independent verifier discharged
     (drafts/swarm105_orbit_cond2_verify.py, mutations 46/46 on record;
     this generator cross-checks its artefact and re-derives span/pi2/im-sigma).
     Quotable form only: tag=im_eq_pi2Gamma_enlarged, GRH=1, Stage-1
     (+ [269] at C13). S1c Gamma_enlarged restatement (basis-only:
     C13 <D0, D5>, t15 <D0, D3, D6, D9, D15>; non-basis orbit divisors
     are relation/calibration checks, not generators) and S1a remain
     labelled obligations; Coleman logs of new basis generators,
     delta_class/GRH removal and the C13 [269] discharge are separate
     owed lanes. Main decides the C13 primary row after the serialized
     Lean check + axioms gate on the enlarged theorems.
  Until the gates clear, this file is a checked-shape finite layer
  awaiting its inputs' adjudication: "cond1+cond2 finite checks
  Lean-checked" may only be claimed after the main agent's
  serialized check returns EXIT:0 (with the axiom gate, design
  §5) AND the gates above are recorded.

  C7 evidence shape: cond2_c7_im_eq_pi2Gamma (im σ = π₂(Γ),
  vacuity route; S1b not applicable, GRH none). The computed
  C7 Y set is validation-only (tag q_computed_validation) and
  is deliberately NOT transcribed as a qSet here: wiring it as
  the C7 proof would import the S1b obligation vacuity avoids.
  C13 evidence shape: cond2_c13 (Y ∩ im σ ⊆ π₂(Γ)); S1b
  (qSet ⊇ q(i(X)+Γ), constancy/partition shape in the frozen
  inputs above) remains a labelled obligation outside this file; GRH too.
  t6 evidence shape: cond2_t6 (Y ∩ im σ ⊆ π₂(Γ)); S1b
  (qSet ⊇ q(i(X)+Γ), constancy/partition shape in the frozen
  inputs above) remains a labelled obligation outside this file.
  t8 evidence shape: cond2_t8 (Y ∩ im σ ⊆ π₂(Γ)); S1b
  (qSet ⊇ q(i(X)+Γ), constancy/partition shape in the frozen
  inputs above) remains a labelled obligation outside this file.
  t5 evidence shape: cond2_t5 (Y ∩ im σ ⊆ π₂(Γ)); S1b
  (qSet ⊇ q(i(X)+Γ), constancy/partition shape in the frozen
  inputs above) remains a labelled obligation outside this file.
  C19 evidence shape: cond2_c19 (Y ∩ im σ ⊆ π₂(Γ)); S1b
  (qSet ⊇ q(i(X)+Γ), constancy/partition shape in the frozen
  inputs above) remains a labelled obligation outside this file; GRH + isoUsed = 1 (kerDimUpper = 7) too.
  t12 evidence shape: cond2_t12 (Y ∩ im σ ⊆ π₂(Γ)); S1b
  (qSet ⊇ q(i(X)+Γ), constancy/partition shape in the frozen
  inputs above) remains a labelled obligation outside this file; GRH too.
  t14 evidence shape: cond2_t14 (Y ∩ im σ ⊆ π₂(Γ)); S1b
  (qSet ⊇ q(i(X)+Γ), constancy/partition shape in the frozen
  inputs above) remains a labelled obligation outside this file; GRH too.
  t10 evidence shape: cond2_t10 (Y ∩ im σ ⊆ π₂(Γ)); S1b
  (qSet ⊇ q(i(X)+Γ), constancy/partition shape in the frozen
  inputs above) remains a labelled obligation outside this file; GRH too.
  t11 evidence shape: cond2_t11 (Y ∩ im σ ⊆ π₂(Γ)); S1b
  (qSet ⊇ q(i(X)+Γ), constancy/partition shape in the frozen
  inputs above) remains a labelled obligation outside this file; GRH too.
  t4 evidence shape: cond2_t4_im_eq_pi2Gamma (im σ = π₂(Γ), vacuity route;
  S1b not applicable, GRH none). No Y set was computed at t4:
  the Selmer export alone is the evidence; wiring a halving
  qSet would import the S1b obligation vacuity avoids.
  C13-enlarged evidence shape: cond2_c13_im_eq_pi2Gamma_enlarged
  (imSigma = pi2GammaEnlarged sorted-list equality; pi2(Gamma_enlarged)
  = im(sigma), so cond2 holds for every q-set at the S1c layer;
  S1b not applicable, GRH + Stage-1 ceilings above).
  t15-enlarged evidence shape: cond2_t15_im_eq_pi2Gamma_enlarged
  (imSigma = pi2GammaEnlarged sorted-list equality; pi2(Gamma_enlarged)
  = im(sigma), so cond2 holds for every q-set at the S1c layer;
  S1b not applicable, GRH + Stage-1 ceilings above).
  No generic StollCert with a mandatory qSet field: the curves'
  cond2 evidence genuinely differs in shape.

  Imports: none at all (Init.Prelude only; List Bool,
  decide +kernel; never native_decide). Never `import Mathlib`
  wholesale. Prelude-only means no `OfNat ℕ 0` instance, so numeral
  patterns are banned below: `allCoeffs` matches on the
  `Nat.zero`/`Nat.succ` constructors explicitly (the
  2026-12-19 check, check_20261219_cond2_bridge.log,
  EXIT:1, failed exactly there at the old `| 0 =>` pattern,
  leaving `allCoeffs` opaque and every `decide` touching it
  stuck; the three checks not mentioning `allCoeffs`
  passed). All finite checks use `decide +kernel`
  (GateCert3 precedent) so kernel reduction, not elaborator
  whnf, unfolds `allCoeffs`/`combo`.
-/

namespace GoormaghtighH2StollCond2

/-- Coordinatewise xor of two F₂ vectors (zipWith; lengths are
    pinned by the shape guards below, so truncation never bites
    on the transcribed data). -/
def xorVec : List Bool → List Bool → List Bool :=
  List.zipWith Bool.xor

/-- F₂-linear combination of `cols` selected by `coeffs`:
    fold xor over the selected columns, starting from the zero
    vector of the first column's length (localDim). -/
def combo (cols : List (List Bool)) (coeffs : List Bool) :
    List Bool :=
  (cols.zip coeffs).foldl
    (fun acc p => if p.2 then xorVec acc p.1 else acc)
    (List.replicate
      (match cols with | [] => 0 | c :: _ => c.length) false)

/-- All 2^s coefficient vectors. Order: first coordinate
    fastest; for s = 2, [00, 10, 01, 11] reading each list
    left-to-right, so the colspace enumeration is
    [0, col₁, col₂, col₁ ⊕ col₂]. -/
def allCoeffs : Nat → List (List Bool)
  | Nat.zero => [[]]
  | Nat.succ n =>
      (allCoeffs n).flatMap fun c => [false :: c, true :: c]

def zero15 : List Bool := List.replicate 15 false

def zero27 : List Bool := List.replicate 27 false

def zero13 : List Bool := List.replicate 13 false

def zero17 : List Bool := List.replicate 17 false

def zero11 : List Bool := List.replicate 11 false

def zero39 : List Bool := List.replicate 39 false

def zero25 : List Bool := List.replicate 25 false

def zero29 : List Bool := List.replicate 29 false

def zero21 : List Bool := List.replicate 21 false

def zero23 : List Bool := List.replicate 23 false

def zero9 : List Bool := List.replicate 9 false

def zero31 : List Bool := List.replicate 31 false

/-! ## Generated data: C7 (localDim 15, s = 1, kerSigmaDim = 0) -/

/-- Columns of σ at C7 (= e₁₁ in testLabels7 coordinates). -/
def sigmaCols7 : List (List Bool) :=
  [
    [false, false, false, false, false, false, false, false, false, false, false, true, false, false, false]
  ]

/-- σ(D0) at C7, d0Coords = [1]. -/
def sigmaD0_7 : List Bool :=
  [false, false, false, false, false, false, false, false, false, false, false, true, false, false, false]

/-- π₂(Γ) at C7 = {0, σ(D0)}. -/
def pi2Gamma7 : List (List Bool) :=
  [
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false],
    [false, false, false, false, false, false, false, false, false, false, false, true, false, false, false]
  ]

/-- Pairing-coordinate labels pinning the C7 vectors above:
    a re-export permuting test elements must change this list,
    so stale vectors cannot silently typecheck against it. -/
def testLabels7 : List String :=
  [
    "ambient_a0",
    "ambient_a1",
    "ambient_a2",
    "ambient_a3",
    "ambient_a4",
    "ambient_a5",
    "ambient_a6",
    "ambient_a7",
    "ambient_a8",
    "ambient_a9",
    "ambient_a10",
    "ambient_a11",
    "ambient_a12",
    "ambient_a14",
    "ambient_a15"
  ]

/-! ## Generated data: C13 (localDim 27, s = 2, kerSigmaDim = 0)
    GRH-ambient; Selmer-verifier FAIL unadjudicated (see header). -/

/-- Columns of σ at C13. -/
def sigmaCols13 : List (List Bool) :=
  [
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, true, true, true, true, false, true, true, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, false, false, true, true, true, true, true, false, false, true]
  ]

/-- σ(D0) at C13, d0Coords = [1, 1]: xor of the two columns. -/
def sigmaD0_13 : List Bool :=
  [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, true, true, false, false, false, false, true, true, true, false]

/-- π₂(Γ) at C13 = {0, σ(D0)}. -/
def pi2Gamma13 : List (List Bool) :=
  [
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, true, true, false, false, false, false, true, true, true, false]
  ]

/-- qSet13 = Y, the computed halving q-set at C13 (|Y| = 4).
    Its status as q(i(X)+Γ) is labelled S1b, not proved here;
    only the finite intersection check cond2_c13 is. -/
def qSet13 : List (List Bool) :=
  [
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, true, true, false, false, false, false, true, true, true, false],
    [false, false, false, false, true, false, true, true, true, true, false, true, true, false, false, false, false, true, false, true, true, true, false, false, true, false, true],
    [false, false, false, false, true, false, true, true, true, true, false, true, true, false, false, true, true, false, true, true, true, true, false, true, false, true, true]
  ]

/-- Pairing-coordinate labels pinning the C13 vectors above. -/
def testLabels13 : List String :=
  [
    "ambient_a0",
    "ambient_a1",
    "ambient_a2",
    "ambient_a3",
    "ambient_a4",
    "ambient_a5",
    "ambient_a6",
    "ambient_a7",
    "ambient_a8",
    "ambient_a9",
    "ambient_a10",
    "ambient_a11",
    "ambient_a12",
    "ambient_a13",
    "ambient_a14",
    "ambient_a15",
    "ambient_a16",
    "ambient_a17",
    "ambient_a18",
    "ambient_a19",
    "ambient_a20",
    "ambient_a21",
    "ambient_a22",
    "ambient_a23",
    "ambient_a24",
    "ambient_a26",
    "ambient_a27"
  ]

/-! ## Generated data: t6 (localDim 13, s = 3, kerSigmaDim = 0)
    GRH-free (bnfcertify=1); depUsed = 1 (see header). Note zero13's suffix is the localDim,
    not a curve index. -/

/-- Columns of σ at t6. -/
def sigmaCols6 : List (List Bool) :=
  [
    [false, false, false, false, false, false, false, false, false, false, true, false, false],
    [false, false, false, false, false, false, false, false, false, false, true, true, false],
    [false, false, true, false, true, false, false, false, false, false, false, false, false]
  ]

/-- σ(D0) at t6, d0Coords = [1, 1, 0]. -/
def sigmaD0_6 : List Bool :=
  [false, false, false, false, false, false, false, false, false, false, false, true, false]

/-- π₂(Γ) at t6 = {0, σ(D0)}. -/
def pi2Gamma6 : List (List Bool) :=
  [
    [false, false, false, false, false, false, false, false, false, false, false, false, false],
    [false, false, false, false, false, false, false, false, false, false, false, true, false]
  ]

/-- qSet6 = Y, the computed halving q-set at t6 (|Y| = 4), export order.
    Its status as q(i(X)+Γ) is labelled S1b, not proved here;
    only the finite intersection check cond2_t6 is. -/
def qSet6 : List (List Bool) :=
  [
    [false, false, false, false, false, false, false, false, false, false, false, false, false],
    [false, false, false, false, false, false, false, false, false, false, false, true, false],
    [false, true, true, true, false, false, false, false, false, false, true, false, false],
    [false, true, true, true, false, false, false, false, false, false, true, true, false]
  ]

/-- Pairing-coordinate labels pinning the t6 vectors above. -/
def testLabels6 : List String :=
  [
    "ambient_a0",
    "ambient_a1",
    "ambient_a2",
    "ambient_a3",
    "ambient_a4",
    "ambient_a5",
    "ambient_a6",
    "ambient_a7",
    "ambient_a8",
    "ambient_a9",
    "ambient_a10",
    "ambient_a11",
    "one_plus_pi2_pow_2"
  ]

/-! ## Generated data: t8 (localDim 17, s = 3, kerSigmaDim = 0)
    GRH-free (bnfcertify=1); depUsed = 0 (see header). Note zero17's suffix is the localDim,
    not a curve index. -/

/-- Columns of σ at t8. -/
def sigmaCols8 : List (List Bool) :=
  [
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, true],
    [false, false, false, false, false, false, false, false, false, false, true, true, true, true, false, true, true],
    [false, false, false, false, false, false, false, false, false, false, true, true, true, true, false, true, false]
  ]

/-- σ(D0) at t8, d0Coords = [1, 0, 1]. -/
def sigmaD0_8 : List Bool :=
  [false, false, false, false, false, false, false, false, false, false, true, true, true, true, true, false, true]

/-- π₂(Γ) at t8 = {0, σ(D0)}. -/
def pi2Gamma8 : List (List Bool) :=
  [
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false],
    [false, false, false, false, false, false, false, false, false, false, true, true, true, true, true, false, true]
  ]

/-- qSet8 = Y, the computed halving q-set at t8 (|Y| = 4), export order.
    Its status as q(i(X)+Γ) is labelled S1b, not proved here;
    only the finite intersection check cond2_t8 is. -/
def qSet8 : List (List Bool) :=
  [
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false],
    [false, false, false, false, false, false, false, false, false, false, true, true, true, true, true, false, true],
    [false, true, false, false, true, true, false, true, false, false, false, true, true, true, true, true, true],
    [false, true, false, false, true, true, false, true, false, false, true, false, false, false, false, true, false]
  ]

/-- Pairing-coordinate labels pinning the t8 vectors above. -/
def testLabels8 : List String :=
  [
    "ambient_a0",
    "ambient_a1",
    "ambient_a2",
    "ambient_a3",
    "ambient_a4",
    "ambient_a5",
    "ambient_a6",
    "ambient_a7",
    "ambient_a8",
    "ambient_a9",
    "ambient_a10",
    "ambient_a11",
    "ambient_a13",
    "ambient_a14",
    "ambient_a15",
    "ambient_a16",
    "ambient_a21"
  ]

/-! ## Generated data: t5 (localDim 11, s = 2, kerSigmaDim = 0)
    GRH-free (bnfcertify=1); depUsed = 0 (see header). Note zero11's suffix is the localDim,
    not a curve index. -/

/-- Columns of σ at t5. -/
def sigmaCols5 : List (List Bool) :=
  [
    [false, false, false, false, false, false, false, false, true, false, false],
    [false, false, false, false, false, false, false, false, false, true, false]
  ]

/-- σ(D0) at t5, d0Coords = [0, 1]: second sigma column; the other kernel
    vector is UNIDENTIFIED (never label d3). -/
def sigmaD0_5 : List Bool :=
  [false, false, false, false, false, false, false, false, false, true, false]

/-- π₂(Γ) at t5 = {0, σ(D0)}. -/
def pi2Gamma5 : List (List Bool) :=
  [
    [false, false, false, false, false, false, false, false, false, false, false],
    [false, false, false, false, false, false, false, false, false, true, false]
  ]

/-- qSet5 = Y, the computed halving q-set at t5 (|Y| = 4), export order.
    Its status as q(i(X)+Γ) is labelled S1b, not proved here;
    only the finite intersection check cond2_t5 is. -/
def qSet5 : List (List Bool) :=
  [
    [false, false, false, false, false, false, false, false, false, false, false],
    [false, false, false, false, false, false, false, false, false, true, false],
    [false, true, false, true, false, false, false, false, true, false, true],
    [false, true, false, true, false, false, false, false, true, true, true]
  ]

/-- Pairing-coordinate labels pinning the t5 vectors above (note the ambient_a8 gap:
    labels are data, a re-export permuting test elements must
    change this list). -/
def testLabels5 : List String :=
  [
    "ambient_a0",
    "ambient_a1",
    "ambient_a2",
    "ambient_a3",
    "ambient_a4",
    "ambient_a5",
    "ambient_a6",
    "ambient_a7",
    "ambient_a9",
    "ambient_a10",
    "ambient_a11"
  ]

/-! ## Generated data: C19 (localDim 39, s = 6, kerSigmaDim = 0)
    GRH-ambient + isoUsed = 1 (kerDimUpper = 7); see header gates. -/

/-- Columns of σ at C19. -/
def sigmaCols19 : List (List Bool) :=
  [
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, false, true, false, true, true, true, false, false, true, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, false, false, true, false, true, false, false, false, false, false, true, true, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, true, false, true, false, true, true, false, false, false, true, false, false, true, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, true, true, true, false, true, false, false, true, true, false, false, false, false, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, true, true, true, false, true, false, true, true, false, true, false, false, true, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, false, true, false, false, true, false, true, false, false, false, true]
  ]

/-- σ(D0) at C19, d0Coords = [1, 0, 1, 0, 0, 0]: first sigma column, d0Coords = [1, 0, 1, 0, 0, 0]. -/
def sigmaD0_19 : List Bool :=
  [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, true, false, false, true, true, false, false, true, true, false, false, false, false, true]

/-- π₂(Γ) at C19 = {0, σ(D0)}. -/
def pi2Gamma19 : List (List Bool) :=
  [
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, true, false, false, true, true, false, false, true, true, false, false, false, false, true]
  ]

/-- qSet19 = Y, the computed halving q-set at C19 (|Y| = 4), export order.
    Its status as q(i(X)+Γ) is labelled S1b, not proved here;
    only the finite intersection check cond2_c19 is. -/
def qSet19 : List (List Bool) :=
  [
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, true, false, false, true, true, false, false, true, true, false, false, false, false, true],
    [false, true, true, false, false, false, false, true, true, false, false, true, true, false, true, false, true, true, false, false, false, true, true, false, false, false, false, true, false, true, true, false, false, false, false, false, false, true, true],
    [false, true, true, false, false, false, false, true, true, false, false, true, true, false, true, false, true, true, false, false, false, true, true, true, false, true, false, true, true, false, true, false, true, true, false, false, false, true, false]
  ]

/-- Pairing-coordinate labels pinning the C19 vectors above (note the ambient_a29/a34/a37/a40 gaps:
    labels are data, a re-export permuting test elements must
    change this list). -/
def testLabels19 : List String :=
  [
    "ambient_a0",
    "ambient_a1",
    "ambient_a2",
    "ambient_a3",
    "ambient_a4",
    "ambient_a5",
    "ambient_a6",
    "ambient_a7",
    "ambient_a8",
    "ambient_a9",
    "ambient_a10",
    "ambient_a11",
    "ambient_a12",
    "ambient_a13",
    "ambient_a14",
    "ambient_a15",
    "ambient_a16",
    "ambient_a17",
    "ambient_a18",
    "ambient_a19",
    "ambient_a20",
    "ambient_a21",
    "ambient_a22",
    "ambient_a23",
    "ambient_a24",
    "ambient_a25",
    "ambient_a26",
    "ambient_a27",
    "ambient_a28",
    "ambient_a30",
    "ambient_a31",
    "ambient_a32",
    "ambient_a33",
    "ambient_a35",
    "ambient_a36",
    "ambient_a38",
    "ambient_a39",
    "ambient_a41",
    "ambient_a42"
  ]

/-! ## Generated data: t12 (localDim 25, s = 7, kerSigmaDim = 0)
    GRH-conditional (certify 0/0); quotable under amended gate, benign sqrt-Newton sawtooth (drafts/t12_loss_shift_reconcile.md); exact-loss gate NOT met as written (see header gates). -/

/-- Columns of σ at t12. -/
def sigmaCols12 : List (List Bool) :=
  [
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, false, true, true, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, false, true, false, true, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, false, true, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, true, true, false, false, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, false, false, true, false, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, true, true, false, true, true, false, true, false, true, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, true, true, true, false, false, false, false]
  ]

/-- σ(D0) at t12, d0Coords = [0, 0, 0, 1, 0, 1, 0]. -/
def sigmaD0_12 : List Bool :=
  [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, true, true, false, false, false, true, false, false, true, false]

/-- π₂(Γ) at t12 = {0, σ(D0)}. -/
def pi2Gamma12 : List (List Bool) :=
  [
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, true, true, false, false, false, true, false, false, true, false]
  ]

/-- qSet12 = Y, the computed halving q-set at t12 (|Y| = 4), export order.
    Its status as q(i(X)+Γ) is labelled S1b, not proved here;
    only the finite intersection check cond2_t12 is. -/
def qSet12 : List (List Bool) :=
  [
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, true, true, false, false, false, true, false, false, true, false],
    [false, false, false, false, false, true, true, false, false, true, true, true, false, false, false, false, false, false, true, false, false, true, true, false, false],
    [false, false, false, false, false, true, true, false, false, true, true, true, false, true, false, true, true, false, true, false, true, true, true, true, false]
  ]

/-- Pairing-coordinate labels pinning the t12 vectors above (25 labels; a22/a25 absent, ends ambient_a26). -/
def testLabels12 : List String :=
  [
    "ambient_a0",
    "ambient_a1",
    "ambient_a2",
    "ambient_a3",
    "ambient_a4",
    "ambient_a5",
    "ambient_a6",
    "ambient_a7",
    "ambient_a8",
    "ambient_a9",
    "ambient_a10",
    "ambient_a11",
    "ambient_a12",
    "ambient_a13",
    "ambient_a14",
    "ambient_a15",
    "ambient_a16",
    "ambient_a17",
    "ambient_a18",
    "ambient_a19",
    "ambient_a20",
    "ambient_a21",
    "ambient_a23",
    "ambient_a24",
    "ambient_a26"
  ]

/-! ## Generated data: t14 (localDim 29, s = 6, kerSigmaDim = 0)
    GRH-conditional (certify 0/0); quotable under benign tolerance; Stage-1 not true-annihilator (see header gates). -/

/-- Columns of σ at t14. -/
def sigmaCols14 : List (List Bool) :=
  [
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, true, true, false, false, true, true, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, false, true, true, false, false, true, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, true, true, false, false, false, true, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, false, true, false, true, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, true, true, true, false, true, false, false, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, true, false, true, true, false, true, false]
  ]

/-- σ(D0) at t14, d0Coords = [0, 1, 1, 0, 0, 0]. -/
def sigmaD0_14 : List Bool :=
  [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, false, true, false, false, false, true]

/-- π₂(Γ) at t14 = {0, σ(D0)}. -/
def pi2Gamma14 : List (List Bool) :=
  [
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, false, true, false, false, false, true]
  ]

/-- qSet14 = Y, the computed halving q-set at t14 (|Y| = 4), export order.
    Its status as q(i(X)+Γ) is labelled S1b, not proved here;
    only the finite intersection check cond2_t14 is. -/
def qSet14 : List (List Bool) :=
  [
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, false, true, false, false, false, true],
    [false, false, false, false, false, false, true, false, false, false, true, true, true, false, false, false, false, false, false, false, true, false, true, true, true, true, false, false, true],
    [false, false, false, false, false, false, true, false, false, false, true, true, true, false, false, false, false, false, false, false, true, true, false, true, false, true, false, false, false]
  ]

/-- Pairing-coordinate labels pinning the t14 vectors above (29 labels; a20/a24/a29/a30 absent, ends ambient_a32). -/
def testLabels14 : List String :=
  [
    "ambient_a0",
    "ambient_a1",
    "ambient_a2",
    "ambient_a3",
    "ambient_a4",
    "ambient_a5",
    "ambient_a6",
    "ambient_a7",
    "ambient_a8",
    "ambient_a9",
    "ambient_a10",
    "ambient_a11",
    "ambient_a12",
    "ambient_a13",
    "ambient_a14",
    "ambient_a15",
    "ambient_a16",
    "ambient_a17",
    "ambient_a18",
    "ambient_a19",
    "ambient_a21",
    "ambient_a22",
    "ambient_a23",
    "ambient_a25",
    "ambient_a26",
    "ambient_a27",
    "ambient_a28",
    "ambient_a31",
    "ambient_a32"
  ]

/-! ## Generated data: t10 (localDim 21, s = 2, kerSigmaDim = 0)
    GRH-conditional (certify 0/0); Stage-1 not true-annihilator; prod claimed at N=1340/1350 (diag-to-prod benign loss shift precedent, drafts/t12_loss_shift_reconcile.md) (see header gates). -/

/-- Columns of σ at t10. -/
def sigmaCols10 : List (List Bool) :=
  [
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, true, false, true, false, true, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, true, false, false, false, true, false]
  ]

/-- σ(D0) at t10, d0Coords = [1, 1]. -/
def sigmaD0_10 : List Bool :=
  [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false]

/-- π₂(Γ) at t10 = {0, σ(D0)}. -/
def pi2Gamma10 : List (List Bool) :=
  [
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false]
  ]

/-- qSet10 = Y, the computed halving q-set at t10 (|Y| = 4), export order.
    Its status as q(i(X)+Γ) is labelled S1b, not proved here;
    only the finite intersection check cond2_t10 is. -/
def qSet10 : List (List Bool) :=
  [
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false],
    [false, false, false, false, false, false, true, true, true, true, false, false, false, true, false, false, false, false, false, true, true],
    [false, false, false, false, false, false, true, true, true, true, false, false, false, true, false, false, false, true, false, true, true]
  ]

/-- Pairing-coordinate labels pinning the t10 vectors above (21 labels; a20/a21 absent, ends ambient_a22). -/
def testLabels10 : List String :=
  [
    "ambient_a0",
    "ambient_a1",
    "ambient_a2",
    "ambient_a3",
    "ambient_a4",
    "ambient_a5",
    "ambient_a6",
    "ambient_a7",
    "ambient_a8",
    "ambient_a9",
    "ambient_a10",
    "ambient_a11",
    "ambient_a12",
    "ambient_a13",
    "ambient_a14",
    "ambient_a15",
    "ambient_a16",
    "ambient_a17",
    "ambient_a18",
    "ambient_a19",
    "ambient_a22"
  ]

/-! ## Generated data: t11 (localDim 23, s = 4, kerSigmaDim = 0)
    GRH-conditional (certify 0/0); quotable under benign tolerance (Lmax=3957); Stage-1 not true-annihilator (see header gates). -/

/-- Columns of σ at t11. -/
def sigmaCols11 : List (List Bool) :=
  [
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, true, false, true, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, false, false, false, false, true, false, false, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, false, false, true, false, true, false, true, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, true, true, false, false, true, true, false, true]
  ]

/-- σ(D0) at t11, d0Coords = [1, 0, 1, 0]. -/
def sigmaD0_11 : List Bool :=
  [false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, false, false, false, false, false, false, false, false]

/-- π₂(Γ) at t11 = {0, σ(D0)}. -/
def pi2Gamma11 : List (List Bool) :=
  [
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, false, false, false, false, false, false, false, false]
  ]

/-- qSet11 = Y, the computed halving q-set at t11 (|Y| = 4), export order.
    Its status as q(i(X)+Γ) is labelled S1b, not proved here;
    only the finite intersection check cond2_t11 is. -/
def qSet11 : List (List Bool) :=
  [
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, false, false, false, false, false, false, false, false],
    [false, false, false, false, false, false, true, false, false, false, true, false, false, false, false, true, true, false, false, true, false, false, false],
    [false, false, false, false, false, false, true, false, false, false, true, false, false, true, true, true, true, false, false, true, false, false, false]
  ]

/-- Pairing-coordinate labels pinning the t11 vectors above (23 labels; a20/a21 absent, ends one_plus_pi2_pow_3). -/
def testLabels11 : List String :=
  [
    "ambient_a0",
    "ambient_a1",
    "ambient_a2",
    "ambient_a3",
    "ambient_a4",
    "ambient_a5",
    "ambient_a6",
    "ambient_a7",
    "ambient_a8",
    "ambient_a9",
    "ambient_a10",
    "ambient_a11",
    "ambient_a12",
    "ambient_a13",
    "ambient_a14",
    "ambient_a15",
    "ambient_a16",
    "ambient_a17",
    "ambient_a18",
    "ambient_a19",
    "ambient_a22",
    "ambient_a23",
    "one_plus_pi2_pow_3"
  ]

/-! ## Generated data: t4 (localDim 9, s = 1, kerSigmaDim = 0)
    Selmer-only vacuity (im_eq_pi2Gamma): no q export, no
    halving; GRH-free (bnfcertify=1), isoUsed = depUsed = 0 (see
    header). Note zero9's suffix is the localDim, not a curve
    index. -/

/-- Columns of σ at t4. -/
def sigmaCols4 : List (List Bool) :=
  [
    [false, false, false, false, false, false, true, false, true]
  ]

/-- σ(D0) at t4, d0Coords = [1]. -/
def sigmaD0_4 : List Bool :=
  [false, false, false, false, false, false, true, false, true]

/-! ## Shape guards (all decide +kernel) -/

theorem shape_c7 :
    (∀ col ∈ sigmaCols7, col.length = 15) ∧
    sigmaCols7.length = 1 ∧
    sigmaD0_7.length = 15 ∧
    (∀ v ∈ pi2Gamma7, v.length = 15) ∧
    pi2Gamma7 = [zero15, sigmaD0_7] ∧
    testLabels7.length = 15 ∧
    (allCoeffs 1).length = 2 ∧
    (∀ c ∈ allCoeffs 1, c.length = 1) := by
  decide +kernel

theorem shape_c13 :
    (∀ col ∈ sigmaCols13, col.length = 27) ∧
    sigmaCols13.length = 2 ∧
    sigmaD0_13.length = 27 ∧
    (∀ v ∈ pi2Gamma13, v.length = 27) ∧
    pi2Gamma13 = [zero27, sigmaD0_13] ∧
    (∀ y ∈ qSet13, y.length = 27) ∧
    qSet13.length = 4 ∧
    testLabels13.length = 27 ∧
    (allCoeffs 2).length = 4 ∧
    (∀ c ∈ allCoeffs 2, c.length = 2) := by
  decide +kernel

theorem shape_t6 :
    (∀ col ∈ sigmaCols6, col.length = 13) ∧
    sigmaCols6.length = 3 ∧
    sigmaD0_6.length = 13 ∧
    (∀ v ∈ pi2Gamma6, v.length = 13) ∧
    pi2Gamma6 = [zero13, sigmaD0_6] ∧
    (∀ y ∈ qSet6, y.length = 13) ∧
    qSet6.length = 4 ∧
    qSet6.Nodup ∧
    testLabels6.length = 13 ∧
    (allCoeffs 3).length = 8 ∧
    (∀ c ∈ allCoeffs 3, c.length = 3) := by
  decide +kernel

theorem shape_t8 :
    (∀ col ∈ sigmaCols8, col.length = 17) ∧
    sigmaCols8.length = 3 ∧
    sigmaD0_8.length = 17 ∧
    (∀ v ∈ pi2Gamma8, v.length = 17) ∧
    pi2Gamma8 = [zero17, sigmaD0_8] ∧
    (∀ y ∈ qSet8, y.length = 17) ∧
    qSet8.length = 4 ∧
    qSet8.Nodup ∧
    testLabels8.length = 17 ∧
    (allCoeffs 3).length = 8 ∧
    (∀ c ∈ allCoeffs 3, c.length = 3) := by
  decide +kernel

theorem shape_t5 :
    (∀ col ∈ sigmaCols5, col.length = 11) ∧
    sigmaCols5.length = 2 ∧
    sigmaD0_5.length = 11 ∧
    (∀ v ∈ pi2Gamma5, v.length = 11) ∧
    pi2Gamma5 = [zero11, sigmaD0_5] ∧
    (∀ y ∈ qSet5, y.length = 11) ∧
    qSet5.length = 4 ∧
    qSet5.Nodup ∧
    testLabels5.length = 11 ∧
    (allCoeffs 2).length = 4 ∧
    (∀ c ∈ allCoeffs 2, c.length = 2) := by
  decide +kernel

theorem shape_c19 :
    (∀ col ∈ sigmaCols19, col.length = 39) ∧
    sigmaCols19.length = 6 ∧
    sigmaD0_19.length = 39 ∧
    (∀ v ∈ pi2Gamma19, v.length = 39) ∧
    pi2Gamma19 = [zero39, sigmaD0_19] ∧
    (∀ y ∈ qSet19, y.length = 39) ∧
    qSet19.length = 4 ∧
    qSet19.Nodup ∧
    testLabels19.length = 39 ∧
    (allCoeffs 6).length = 64 ∧
    (∀ c ∈ allCoeffs 6, c.length = 6) := by
  decide +kernel

theorem shape_t12 :
    (∀ col ∈ sigmaCols12, col.length = 25) ∧
    sigmaCols12.length = 7 ∧
    sigmaD0_12.length = 25 ∧
    (∀ v ∈ pi2Gamma12, v.length = 25) ∧
    pi2Gamma12 = [zero25, sigmaD0_12] ∧
    (∀ y ∈ qSet12, y.length = 25) ∧
    qSet12.length = 4 ∧
    qSet12.Nodup ∧
    testLabels12.length = 25 ∧
    (allCoeffs 7).length = 128 ∧
    (∀ c ∈ allCoeffs 7, c.length = 7) := by
  decide +kernel

theorem shape_t14 :
    (∀ col ∈ sigmaCols14, col.length = 29) ∧
    sigmaCols14.length = 6 ∧
    sigmaD0_14.length = 29 ∧
    (∀ v ∈ pi2Gamma14, v.length = 29) ∧
    pi2Gamma14 = [zero29, sigmaD0_14] ∧
    (∀ y ∈ qSet14, y.length = 29) ∧
    qSet14.length = 4 ∧
    qSet14.Nodup ∧
    testLabels14.length = 29 ∧
    (allCoeffs 6).length = 64 ∧
    (∀ c ∈ allCoeffs 6, c.length = 6) := by
  decide +kernel

theorem shape_t10 :
    (∀ col ∈ sigmaCols10, col.length = 21) ∧
    sigmaCols10.length = 2 ∧
    sigmaD0_10.length = 21 ∧
    (∀ v ∈ pi2Gamma10, v.length = 21) ∧
    pi2Gamma10 = [zero21, sigmaD0_10] ∧
    (∀ y ∈ qSet10, y.length = 21) ∧
    qSet10.length = 4 ∧
    qSet10.Nodup ∧
    testLabels10.length = 21 ∧
    (allCoeffs 2).length = 4 ∧
    (∀ c ∈ allCoeffs 2, c.length = 2) := by
  decide +kernel

theorem shape_t11 :
    (∀ col ∈ sigmaCols11, col.length = 23) ∧
    sigmaCols11.length = 4 ∧
    sigmaD0_11.length = 23 ∧
    (∀ v ∈ pi2Gamma11, v.length = 23) ∧
    pi2Gamma11 = [zero23, sigmaD0_11] ∧
    (∀ y ∈ qSet11, y.length = 23) ∧
    qSet11.length = 4 ∧
    qSet11.Nodup ∧
    testLabels11.length = 23 ∧
    (allCoeffs 4).length = 16 ∧
    (∀ c ∈ allCoeffs 4, c.length = 4) := by
  decide +kernel

/-! ## cond1: ker σ ⊆ {0, d0Coords} (finite layer)

    Stoll cond1 at these curves: a coefficient vector mapping
    to 0 under σ is either 0 or the D0 coefficient vector.
    The stronger kerSigmaDim = 0 statements are recorded
    separately below; cond1 is stated in the form the labelled
    S1a/S1c layer consumes. -/

theorem cond1_c7 :
    ∀ c ∈ allCoeffs 1, combo sigmaCols7 c = zero15 →
      c = [false] ∨ c = [true] := by
  decide +kernel

theorem cond1_c13 :
    ∀ c ∈ allCoeffs 2, combo sigmaCols13 c = zero27 →
      c = [false, false] ∨ c = [true, true] := by
  decide +kernel

theorem cond1_t6 :
    ∀ c ∈ allCoeffs 3, combo sigmaCols6 c = zero13 →
      c = [false, false, false] ∨ c = [true, true, false] := by
  decide +kernel

theorem cond1_t8 :
    ∀ c ∈ allCoeffs 3, combo sigmaCols8 c = zero17 →
      c = [false, false, false] ∨ c = [true, false, true] := by
  decide +kernel

theorem cond1_t5 :
    ∀ c ∈ allCoeffs 2, combo sigmaCols5 c = zero11 →
      c = [false, false] ∨ c = [false, true] := by
  decide +kernel

theorem cond1_c19 :
    ∀ c ∈ allCoeffs 6, combo sigmaCols19 c = zero39 →
      c = [false, false, false, false, false, false] ∨ c = [true, false, true, false, false, false] := by
  decide +kernel

theorem cond1_t12 :
    ∀ c ∈ allCoeffs 7, combo sigmaCols12 c = zero25 →
      c = [false, false, false, false, false, false, false] ∨ c = [false, false, false, true, false, true, false] := by
  decide +kernel

theorem cond1_t14 :
    ∀ c ∈ allCoeffs 6, combo sigmaCols14 c = zero29 →
      c = [false, false, false, false, false, false] ∨ c = [false, true, true, false, false, false] := by
  decide +kernel

theorem cond1_t10 :
    ∀ c ∈ allCoeffs 2, combo sigmaCols10 c = zero21 →
      c = [false, false] ∨ c = [true, true] := by
  decide +kernel

theorem cond1_t11 :
    ∀ c ∈ allCoeffs 4, combo sigmaCols11 c = zero23 →
      c = [false, false, false, false] ∨ c = [true, false, true, false] := by
  decide +kernel

/-- Stronger finite fact at C7 (kerSigmaDim = 0 in the export):
    only the zero coefficients map to zero. -/
theorem ker_sigma_c7_trivial :
    ∀ c ∈ allCoeffs 1, combo sigmaCols7 c = zero15 →
      c = [false] := by
  decide +kernel

/-- Stronger finite fact at C13 (kerSigmaDim = 0 in the export):
    only the zero coefficients map to zero. GRH-ambient input;
    see header gates. -/
theorem ker_sigma_c13_trivial :
    ∀ c ∈ allCoeffs 2, combo sigmaCols13 c = zero27 →
      c = [false, false] := by
  decide +kernel

/-- Stronger finite fact at t6 (kerSigmaDim = 0 in the export):
    only the zero coefficients map to zero. GRH-free input;
    depUsed = 1 (see header). -/
theorem ker_sigma_t6_trivial :
    ∀ c ∈ allCoeffs 3, combo sigmaCols6 c = zero13 →
      c = [false, false, false] := by
  decide +kernel

/-- Stronger finite fact at t8 (kerSigmaDim = 0 in the export):
    only the zero coefficients map to zero. GRH-free input;
    depUsed = 0 (see header). -/
theorem ker_sigma_t8_trivial :
    ∀ c ∈ allCoeffs 3, combo sigmaCols8 c = zero17 →
      c = [false, false, false] := by
  decide +kernel

/-- Stronger finite fact at t5 (kerSigmaDim = 0 in the export):
    only the zero coefficients map to zero. GRH-free input;
    depUsed = 0 (see header). -/
theorem ker_sigma_t5_trivial :
    ∀ c ∈ allCoeffs 2, combo sigmaCols5 c = zero11 →
      c = [false, false] := by
  decide +kernel

/-- Stronger finite fact at C19 (kerSigmaDim = 0 in the export):
    only the zero coefficients map to zero. GRH-ambient +
    isoUsed = 1 input; see header gates. -/
theorem ker_sigma_c19_trivial :
    ∀ c ∈ allCoeffs 6, combo sigmaCols19 c = zero39 →
      c = [false, false, false, false, false, false] := by
  decide +kernel

/-- Stronger finite fact at t12 (kerSigmaDim = 0 in the export):
    only the zero coefficients map to zero. GRH-conditional (certify 0/0);
    quotable under amended gate, benign sqrt-Newton sawtooth (drafts/t12_loss_shift_reconcile.md); exact-loss gate NOT met as written (see header gates). -/
theorem ker_sigma_t12_trivial :
    ∀ c ∈ allCoeffs 7, combo sigmaCols12 c = zero25 →
      c = [false, false, false, false, false, false, false] := by
  decide +kernel

/-- Stronger finite fact at t14 (kerSigmaDim = 0 in the export):
    only the zero coefficients map to zero. GRH-conditional (certify 0/0);
    quotable under benign tolerance; Stage-1 not true-annihilator (see header gates). -/
theorem ker_sigma_t14_trivial :
    ∀ c ∈ allCoeffs 6, combo sigmaCols14 c = zero29 →
      c = [false, false, false, false, false, false] := by
  decide +kernel

/-- Stronger finite fact at t10 (kerSigmaDim = 0 in the export):
    only the zero coefficients map to zero. GRH-conditional (certify 0/0);
    Stage-1 not true-annihilator; prod claimed at N=1340/1350 (diag-to-prod benign loss shift precedent, drafts/t12_loss_shift_reconcile.md) (see header gates). -/
theorem ker_sigma_t10_trivial :
    ∀ c ∈ allCoeffs 2, combo sigmaCols10 c = zero21 →
      c = [false, false] := by
  decide +kernel

/-- Stronger finite fact at t11 (kerSigmaDim = 0 in the export):
    only the zero coefficients map to zero. GRH-conditional (certify 0/0);
    quotable under benign tolerance (Lmax=3957); Stage-1 not true-annihilator (see header gates). -/
theorem ker_sigma_t11_trivial :
    ∀ c ∈ allCoeffs 4, combo sigmaCols11 c = zero23 →
      c = [false, false, false, false] := by
  decide +kernel

/-! ## σ(D0) identifications -/

theorem sigmaD0_c7_eq :
    combo sigmaCols7 [true] = sigmaD0_7 := by
  decide +kernel

theorem sigmaD0_c13_eq :
    combo sigmaCols13 [true, true] = sigmaD0_13 := by
  decide +kernel

theorem sigmaD0_t6_eq :
    combo sigmaCols6 [true, true, false] = sigmaD0_6 := by
  decide +kernel

theorem sigmaD0_t8_eq :
    combo sigmaCols8 [true, false, true] = sigmaD0_8 := by
  decide +kernel

theorem sigmaD0_t5_eq :
    combo sigmaCols5 [false, true] = sigmaD0_5 := by
  decide +kernel

theorem sigmaD0_c19_eq :
    combo sigmaCols19 [true, false, true, false, false, false] = sigmaD0_19 := by
  decide +kernel

theorem sigmaD0_t12_eq :
    combo sigmaCols12 [false, false, false, true, false, true, false] = sigmaD0_12 := by
  decide +kernel

theorem sigmaD0_t14_eq :
    combo sigmaCols14 [false, true, true, false, false, false] = sigmaD0_14 := by
  decide +kernel

theorem sigmaD0_t10_eq :
    combo sigmaCols10 [true, true] = sigmaD0_10 := by
  decide +kernel

theorem sigmaD0_t11_eq :
    combo sigmaCols11 [true, false, true, false] = sigmaD0_11 := by
  decide +kernel

/-! ## cond2 (finite layer)

    C7: im σ = π₂(Γ) exactly, and σ(D0) ≠ 0 — the vacuity
    evidence; no q-set enters the C7 proof shape.
    C13: Y ∩ im σ ⊆ π₂(Γ) — the two non-π₂(Γ) colspace
    members (the σ columns themselves) are absent from Y;
    that absence is cond2 at C13, recorded explicitly in
    cond2_c13_columns_excluded.
    t6/t8: Y ∩ im σ ⊆ π₂(Γ) at s = 3 — the six non-π₂(Γ)
    colspace members are absent from Y; recorded explicitly in
    cond2_t6_excluded / cond2_t8_excluded.
    t5: Y ∩ im σ ⊆ π₂(Γ) at s = 2 — the two non-π₂(Γ)
    colspace members (col₁, col₁⊕col₂) are absent from Y; recorded
    explicitly in cond2_t5_excluded.
    C19: Y ∩ im σ ⊆ π₂(Γ) at s = 6 — the 62 non-π₂(Γ)
    colspace members are absent from Y; recorded explicitly in
    cond2_c19_excluded.
    t12: Y ∩ im σ ⊆ π₂(Γ) at s = 7 — the 126 non-π₂(Γ)
    colspace members are absent from Y; recorded explicitly in
    cond2_t12_excluded.
    t14: Y ∩ im σ ⊆ π₂(Γ) at s = 6 — the 62 non-π₂(Γ)
    colspace members are absent from Y; recorded explicitly in
    cond2_t14_excluded.
    t10: Y ∩ im σ ⊆ π₂(Γ) at s = 2 — the two non-π₂(Γ)
    colspace members are absent from Y; recorded explicitly in
    cond2_t10_excluded.
    t11: Y ∩ im σ ⊆ π₂(Γ) at s = 4 — the 14 non-π₂(Γ)
    colspace members are absent from Y; recorded explicitly in
    cond2_t11_excluded.
    t4: im σ = π₂(Γ) exactly, and σ(D0) ≠ 0 — the vacuity
    evidence; no q-set enters the t4 proof shape. -/

theorem cond2_c7_im_eq_pi2Gamma :
    (allCoeffs 1).map (combo sigmaCols7) = [zero15, sigmaD0_7] ∧
    sigmaD0_7 ≠ zero15 := by
  decide +kernel

theorem cond2_c13 :
    ∀ y ∈ qSet13,
      y ∈ (allCoeffs 2).map (combo sigmaCols13) →
      y = zero27 ∨ y = sigmaD0_13 := by
  decide +kernel

/-- The excluded im-σ elements at C13 (cond2_excluded_in_Y = []
    in the export): neither σ column lies in qSet13. -/
theorem cond2_c13_columns_excluded :
    ∀ col ∈ sigmaCols13, col ∉ qSet13 := by
  decide +kernel

/-- Full C13 colspace enumeration, for the labelled layer's
    reference: [0, col₁, col₂, σ(D0)] in allCoeffs order. -/
theorem im_sigma_c13_enumeration :
    (allCoeffs 2).map (combo sigmaCols13) =
      [zero27] ++ sigmaCols13 ++ [sigmaD0_13] := by
  decide +kernel

theorem cond2_t6 :
    ∀ y ∈ qSet6,
      y ∈ (allCoeffs 3).map (combo sigmaCols6) →
      y = zero13 ∨ y = sigmaD0_6 := by
  decide +kernel

/-- The 6 excluded im-σ elements at t6 (cond2_excluded_in_Y = []
    in the export): no non-π₂(Γ) colspace member lies in qSet6. -/
theorem cond2_t6_excluded :
    ∀ v ∈ (allCoeffs 3).map (combo sigmaCols6),
      v ≠ zero13 → v ≠ sigmaD0_6 → v ∉ qSet6 := by
  decide +kernel

/-- Full t6 colspace enumeration size/distinctness, for the
    labelled layer's reference (kerSigmaDim = 0 content). -/
theorem im_sigma_t6_enumeration :
    ((allCoeffs 3).map (combo sigmaCols6)).length = 8 ∧
    ((allCoeffs 3).map (combo sigmaCols6)).Nodup := by
  decide +kernel

theorem cond2_t8 :
    ∀ y ∈ qSet8,
      y ∈ (allCoeffs 3).map (combo sigmaCols8) →
      y = zero17 ∨ y = sigmaD0_8 := by
  decide +kernel

/-- The 6 excluded im-σ elements at t8 (cond2_excluded_in_Y = []
    in the export): no non-π₂(Γ) colspace member lies in qSet8. -/
theorem cond2_t8_excluded :
    ∀ v ∈ (allCoeffs 3).map (combo sigmaCols8),
      v ≠ zero17 → v ≠ sigmaD0_8 → v ∉ qSet8 := by
  decide +kernel

/-- Full t8 colspace enumeration size/distinctness, for the
    labelled layer's reference (kerSigmaDim = 0 content). -/
theorem im_sigma_t8_enumeration :
    ((allCoeffs 3).map (combo sigmaCols8)).length = 8 ∧
    ((allCoeffs 3).map (combo sigmaCols8)).Nodup := by
  decide +kernel

theorem cond2_t5 :
    ∀ y ∈ qSet5,
      y ∈ (allCoeffs 2).map (combo sigmaCols5) →
      y = zero11 ∨ y = sigmaD0_5 := by
  decide +kernel

/-- The 2 excluded im-σ elements at t5 (cond2_excluded_in_Y = []
    in the export): no non-π₂(Γ) colspace member lies in qSet5. -/
theorem cond2_t5_excluded :
    ∀ v ∈ (allCoeffs 2).map (combo sigmaCols5),
      v ≠ zero11 → v ≠ sigmaD0_5 → v ∉ qSet5 := by
  decide +kernel

/-- Full t5 colspace enumeration size/distinctness, for the
    labelled layer's reference (kerSigmaDim = 0 content). -/
theorem im_sigma_t5_enumeration :
    ((allCoeffs 2).map (combo sigmaCols5)).length = 4 ∧
    ((allCoeffs 2).map (combo sigmaCols5)).Nodup := by
  decide +kernel

theorem cond2_c19 :
    ∀ y ∈ qSet19,
      y ∈ (allCoeffs 6).map (combo sigmaCols19) →
      y = zero39 ∨ y = sigmaD0_19 := by
  decide +kernel

/-- The 62 excluded im-σ elements at C19 (cond2_excluded_in_Y = []
    in the export): no non-π₂(Γ) colspace member lies in qSet19. -/
theorem cond2_c19_excluded :
    ∀ v ∈ (allCoeffs 6).map (combo sigmaCols19),
      v ≠ zero39 → v ≠ sigmaD0_19 → v ∉ qSet19 := by
  decide +kernel

/-- Full C19 colspace enumeration size/distinctness, for the
    labelled layer's reference (kerSigmaDim = 0 content). -/
theorem im_sigma_c19_enumeration :
    ((allCoeffs 6).map (combo sigmaCols19)).length = 64 ∧
    ((allCoeffs 6).map (combo sigmaCols19)).Nodup := by
  decide +kernel

theorem cond2_t12 :
    ∀ y ∈ qSet12,
      y ∈ (allCoeffs 7).map (combo sigmaCols12) →
      y = zero25 ∨ y = sigmaD0_12 := by
  decide +kernel

/-- The 126 excluded im-σ elements at t12 (cond2_excluded_in_Y = []
    in the export): no non-π₂(Γ) colspace member lies in qSet12. -/
theorem cond2_t12_excluded :
    ∀ v ∈ (allCoeffs 7).map (combo sigmaCols12),
      v ≠ zero25 → v ≠ sigmaD0_12 → v ∉ qSet12 := by
  decide +kernel

/-- Full t12 colspace enumeration size, for the
    labelled layer's reference (kerSigmaDim = 0 content). -/
theorem im_sigma_t12_enumeration :
    ((allCoeffs 7).map (combo sigmaCols12)).length = 128 := by
  decide +kernel

theorem cond2_t14 :
    ∀ y ∈ qSet14,
      y ∈ (allCoeffs 6).map (combo sigmaCols14) →
      y = zero29 ∨ y = sigmaD0_14 := by
  decide +kernel

/-- The 62 excluded im-σ elements at t14 (cond2_excluded_in_Y = []
    in the export): no non-π₂(Γ) colspace member lies in qSet14. -/
theorem cond2_t14_excluded :
    ∀ v ∈ (allCoeffs 6).map (combo sigmaCols14),
      v ≠ zero29 → v ≠ sigmaD0_14 → v ∉ qSet14 := by
  decide +kernel

/-- Full t14 colspace enumeration size/distinctness, for the
    labelled layer's reference (kerSigmaDim = 0 content). -/
theorem im_sigma_t14_enumeration :
    ((allCoeffs 6).map (combo sigmaCols14)).length = 64 ∧
    ((allCoeffs 6).map (combo sigmaCols14)).Nodup := by
  decide +kernel

theorem cond2_t10 :
    ∀ y ∈ qSet10,
      y ∈ (allCoeffs 2).map (combo sigmaCols10) →
      y = zero21 ∨ y = sigmaD0_10 := by
  decide +kernel

/-- The 2 excluded im-σ elements at t10 (cond2_excluded_in_Y = []
    in the export): no non-π₂(Γ) colspace member lies in qSet10. -/
theorem cond2_t10_excluded :
    ∀ v ∈ (allCoeffs 2).map (combo sigmaCols10),
      v ≠ zero21 → v ≠ sigmaD0_10 → v ∉ qSet10 := by
  decide +kernel

/-- Full t10 colspace enumeration size/distinctness, for the
    labelled layer's reference (kerSigmaDim = 0 content). -/
theorem im_sigma_t10_enumeration :
    ((allCoeffs 2).map (combo sigmaCols10)).length = 4 ∧
    ((allCoeffs 2).map (combo sigmaCols10)).Nodup := by
  decide +kernel

theorem cond2_t11 :
    ∀ y ∈ qSet11,
      y ∈ (allCoeffs 4).map (combo sigmaCols11) →
      y = zero23 ∨ y = sigmaD0_11 := by
  decide +kernel

/-- The 14 excluded im-σ elements at t11 (cond2_excluded_in_Y = []
    in the export): no non-π₂(Γ) colspace member lies in qSet11. -/
theorem cond2_t11_excluded :
    ∀ v ∈ (allCoeffs 4).map (combo sigmaCols11),
      v ≠ zero23 → v ≠ sigmaD0_11 → v ∉ qSet11 := by
  decide +kernel

/-- Full t11 colspace enumeration size/distinctness, for the
    labelled layer's reference (kerSigmaDim = 0 content). -/
theorem im_sigma_t11_enumeration :
    ((allCoeffs 4).map (combo sigmaCols11)).length = 16 ∧
    ((allCoeffs 4).map (combo sigmaCols11)).Nodup := by
  decide +kernel

theorem cond2_t4_im_eq_pi2Gamma :
    (allCoeffs 1).map (combo sigmaCols4) = [zero9, sigmaD0_4] ∧
    sigmaD0_4 ≠ zero9 := by
  decide +kernel

/-! ## Enlarged Gamma: C13 (localDim 27, s = 2, kerSigmaDim = 0)
    tag = im_eq_pi2Gamma_enlarged, q_computed = 0; GRH-ambient,
    Stage-1 not true-annihilator (see header ceilings). Basis-only
    Gamma_enlarged = <D0, D5>; non-basis orbit
    divisors are relation/calibration checks, not generators. -/

/-- Basis coords of Gamma_enlarged at C13: D0, D5 (A, phi=4);
    basis-only Gamma_enlarged, S1c wording in header. -/
def gammaCoords13Enlarged : List (List Bool) :=
  [
    [true, true],
    [true, false]
  ]

/-- pi2(Gamma_enlarged) at C13: sorted enumeration,
    4 vectors of length 27. -/
def pi2Gamma13Enlarged : List (List Bool) :=
  [
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, true, true, true, true, false, true, true, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, false, false, true, true, true, true, true, false, false, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, true, true, false, false, false, false, true, true, true, false]
  ]

/-- im(sigma) at C13: sorted enumeration, 4 vectors
    of length 27. -/
def imSigma13 : List (List Bool) :=
  [
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, true, true, true, true, false, true, true, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, false, false, true, true, true, true, true, false, false, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, true, true, false, false, false, false, true, true, true, false]
  ]

theorem shape_c13_enlarged :
    (∀ col ∈ sigmaCols13, col.length = 27) ∧
    sigmaCols13.length = 2 ∧
    (∀ v ∈ gammaCoords13Enlarged, v.length = 2) ∧
    gammaCoords13Enlarged.length = 2 ∧
    (∀ v ∈ pi2Gamma13Enlarged, v.length = 27) ∧
    pi2Gamma13Enlarged.length = 4 ∧ pi2Gamma13Enlarged.Nodup ∧
    (∀ v ∈ imSigma13, v.length = 27) ∧
    imSigma13.length = 4 ∧ imSigma13.Nodup := by
  decide +kernel

theorem span_gamma_c13_enlarged_eq_univ :
    ∀ c ∈ allCoeffs 2,
      c ∈ (allCoeffs 2).map (combo gammaCoords13Enlarged) := by
  decide +kernel

theorem cond1_c13_enlarged :
    ∀ c ∈ allCoeffs 2, combo sigmaCols13 c = zero27 →
      c ∈ (allCoeffs 2).map (combo gammaCoords13Enlarged) := by
  decide +kernel

/-- Headline at C13: pi2(Gamma_enlarged) = im(sigma) as
    sorted lists; cond2 for every q-set follows at the S1c layer,
    not in this file. -/
theorem cond2_c13_im_eq_pi2Gamma_enlarged :
    imSigma13 = pi2Gamma13Enlarged := by
  decide +kernel

/-! ## Enlarged Gamma: t15 (localDim 31, s = 5, kerSigmaDim = 0)
    tag = im_eq_pi2Gamma_enlarged, q_computed = 0; GRH-ambient,
    Stage-1 not true-annihilator (see header ceilings). Basis-only
    Gamma_enlarged = <D0, D3, D6, D9, D15>; non-basis orbit
    divisors are relation/calibration checks, not generators. -/

/-- Columns of σ at t15 (enlarged row; no q export). -/
def sigmaCols15 : List (List Bool) :=
  [
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, false, true, true, false, false, true, false, false, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, false, false, true, false, true, false, true, false, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, false, true, false, false, true, true, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, true, false, false, false, true, false, false, false, false, true, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, false, true, true, false, false, true]
  ]

/-- σ(D0) at t15, d0Coords = [0, 1, 1, 1, 1]. -/
def sigmaD0_15 : List Bool :=
  [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, true, true, true, true, false, true, false, true, false, false, true]

/-- Basis coords of Gamma_enlarged at t15: D0, D3 (B/C, phi=2), D6 (C, phi=2), D9 (B, phi=6), D15 (C, phi=8);
    basis-only Gamma_enlarged, S1c wording in header. -/
def gammaCoords15Enlarged : List (List Bool) :=
  [
    [false, true, true, true, true],
    [false, true, true, true, false],
    [true, false, false, false, false],
    [false, false, false, true, true],
    [false, false, true, false, false]
  ]

/-- pi2(Gamma_enlarged) at t15: sorted enumeration,
    32 vectors of length 31. -/
def pi2Gamma15Enlarged : List (List Bool) :=
  [
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, true, true, true, false, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, true, true, true, false, true, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, false, true, false, false, true, true, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, true, false, false, true, true, false, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, true, true, false, true, false, false, false, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, false, true, true, true, false, true, true, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, true, true, true, false, true, false, true, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, false, true, true, false, false, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, true, false, false, false, false, true, false, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, true, false, false, true, false, false, false, true, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, true, true, false, true, true, true, true, true, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, false, false, true, false, true, false, true, false, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, false, true, true, false, false, true, false, false, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, true, false, true, true, false, true, true, true, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, true, true, true, true, true, false, false, true, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, false, false, false, true, false, true, true, false, true, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, false, false, true, true, false, false, false, true, true, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, false, true, false, true, true, false, false, false, false, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, false, true, true, true, true, true, true, true, false, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, true, false, false, false, false, true, false, true, true, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, true, false, true, false, false, false, true, false, true, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, true, true, false, false, true, false, true, true, false, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, true, true, true, false, true, true, false, false, false, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, true, false, false, false, true, false, false, false, false, true, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, true, false, false, true, true, false, true, true, true, true, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, true, false, true, false, true, true, true, true, false, false, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, true, false, true, true, true, true, false, false, true, false, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, true, true, false, false, false, false, false, true, true, true, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, true, true, false, true, false, false, true, false, false, true, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, true, true, true, false, false, true, true, false, true, false, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, true, true, true, true, false, true, false, true, false, false, true]
  ]

/-- im(sigma) at t15: sorted enumeration, 32 vectors
    of length 31. -/
def imSigma15 : List (List Bool) :=
  [
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, true, true, true, false, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, true, true, true, false, true, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, false, true, false, false, true, true, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, true, false, false, true, true, false, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, true, true, false, true, false, false, false, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, false, true, true, true, false, true, true, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, true, true, true, false, true, false, true, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, false, true, true, false, false, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, true, false, false, false, false, true, false, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, true, false, false, true, false, false, false, true, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, true, true, false, true, true, true, true, true, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, false, false, true, false, true, false, true, false, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, false, true, true, false, false, true, false, false, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, true, false, true, true, false, true, true, true, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, true, true, true, true, true, false, false, true, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, false, false, false, true, false, true, true, false, true, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, false, false, true, true, false, false, false, true, true, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, false, true, false, true, true, false, false, false, false, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, false, true, true, true, true, true, true, true, false, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, true, false, false, false, false, true, false, true, true, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, true, false, true, false, false, false, true, false, true, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, true, true, false, false, true, false, true, true, false, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, true, true, true, false, true, true, false, false, false, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, true, false, false, false, true, false, false, false, false, true, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, true, false, false, true, true, false, true, true, true, true, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, true, false, true, false, true, true, true, true, false, false, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, true, false, true, true, true, true, false, false, true, false, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, true, true, false, false, false, false, false, true, true, true, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, true, true, false, true, false, false, true, false, false, true, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, true, true, true, false, false, true, true, false, true, false, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, true, true, true, true, false, true, false, true, false, false, true]
  ]

theorem shape_t15_enlarged :
    (∀ col ∈ sigmaCols15, col.length = 31) ∧
    sigmaCols15.length = 5 ∧
    (∀ v ∈ gammaCoords15Enlarged, v.length = 5) ∧
    gammaCoords15Enlarged.length = 5 ∧
    (∀ v ∈ pi2Gamma15Enlarged, v.length = 31) ∧
    pi2Gamma15Enlarged.length = 32 ∧ pi2Gamma15Enlarged.Nodup ∧
    (∀ v ∈ imSigma15, v.length = 31) ∧
    imSigma15.length = 32 ∧ imSigma15.Nodup := by
  decide +kernel

theorem span_gamma_t15_enlarged_eq_univ :
    ∀ c ∈ allCoeffs 5,
      c ∈ (allCoeffs 5).map (combo gammaCoords15Enlarged) := by
  decide +kernel

theorem cond1_t15_enlarged :
    ∀ c ∈ allCoeffs 5, combo sigmaCols15 c = zero31 →
      c ∈ (allCoeffs 5).map (combo gammaCoords15Enlarged) := by
  decide +kernel

/-- Headline at t15: pi2(Gamma_enlarged) = im(sigma) as
    sorted lists; cond2 for every q-set follows at the S1c layer,
    not in this file. -/
theorem cond2_t15_im_eq_pi2Gamma_enlarged :
    imSigma15 = pi2Gamma15Enlarged := by
  decide +kernel

end GoormaghtighH2StollCond2

/-
  Friction footer (swarm7 4/10, this file only; no Lean run,
  no git, no heavy CAS by author — main agent serializes the
  §5 step 1 check):
  - Slowed by: plan §1 gates (stoll_q verifier PASS, C13 Selmer
    verifier FAIL adjudication) are still open, yet Stage I
    transcription was tasked now; resolved by transcribing with
    the gates flagged in the header and C13 explicitly not
    certificate-grade, rather than silently freezing disputed
    coordinates as cert data. Also the generator itself could
    not be persisted (disjoint scope: this file only), so
    byte-identical regeneration depends on the header's
    generator description until main homes the script.
  - Guessed: `decide` closes every finite check at these sizes
    (≤27-bit vectors, ≤4 combos, |Y| = 4), including the
    ∀-∈-list forms via core decidableBAll; fallback
    `decide +kernel` pre-registered in the header. `combo`'s
    zero-vector length taken from the first column (plan §3
    sketch left the localDim source implicit); shape guards
    pin every column/Y/label length so zip truncation in
    xorVec/combo cannot bite on this data.
  - Rule that would help: when a plan's §1-style gates precede
    transcription but a swarm brief tasks transcription first,
    the brief should say whether to transcribe-with-gates-
    flagged (done here) or wait; and generated-file briefs
    should name a home for the generator script so regeneration
    is a diff, not a reconstruction from a header description.
-/

/-
  Friction footer (swarm8 1/10, this file only; no Lean run,
  no git, no heavy CAS by author — main agent rechecks):
  - Slowed by: the EXIT:1 log's nine `decide` failures look
    like nine problems but are one: the `:86` synthInstanceFailed
    (`OfNat ℕ 0`, absent in Init.Prelude-only/no-import files)
    broke `allCoeffs`, and every failing `decide` is exactly a
    statement mentioning `allCoeffs` (stuck terms all contain
    it); the three `allCoeffs`-free checks passed. Diagnosing
    that correlation, not restating statements, was the work.
  - Guessed: constructor patterns `Nat.zero`/`Nat.succ`
    elaborate Prelude-only (no OfNat/HAdd needed) and
    `decide +kernel` syntax is available wherever plain
    `decide` was (same core tactic); kernel reduction then
    unfolds `allCoeffs`/`combo` at these sizes. Statements
    deliberately unchanged (no Bool-equality restatement):
    the labelled S1a/S1c/S1b layer consumes the ∀-∈ forms,
    and the finite content was verified true by an author-side
    Python simulation of the transcribed Bool data (all shape/
    cond1/ker/σ(D0)/cond2/enumeration checks true), so a
    recheck failure would be elaboration, not false data.
  - Rule that would help: no-import draft briefs should state
    "Prelude-only: no numeral patterns, no OfNat" up front —
    or decide once whether standalone drafts may `import Init`
    (one line, would also have fixed `:86`) instead of each
    author rediscovering the Prelude boundary from a check log.
-/
#print axioms GoormaghtighH2StollCond2.shape_c13_enlarged
#print axioms GoormaghtighH2StollCond2.span_gamma_c13_enlarged_eq_univ
#print axioms GoormaghtighH2StollCond2.cond1_c13_enlarged
#print axioms GoormaghtighH2StollCond2.cond2_c13_im_eq_pi2Gamma_enlarged
#print axioms GoormaghtighH2StollCond2.shape_t15_enlarged
#print axioms GoormaghtighH2StollCond2.span_gamma_t15_enlarged_eq_univ
#print axioms GoormaghtighH2StollCond2.cond1_t15_enlarged
#print axioms GoormaghtighH2StollCond2.cond2_t15_im_eq_pi2Gamma_enlarged
