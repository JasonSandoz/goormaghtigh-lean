# lane118-6 — Coleman true-annihilator assembly / promotion gate (post fused PASS)

Verdict first: **H2 OPEN, closes=0, promotions=0, true_ann_fused=0.**
Fused Lean PASS (GHA 51151868211) + slice-true-Ann modulo theory do
**not** promote: no `T8FusedCert` instance is constructed anywhere,
rows 87–97 are all OPEN, row 98 absent. A checked structure +
corollary consuming only `annihilator_vanishes_of_stoll_t8` +
`series_shape` is assembly scaffolding, not a discharged annihilator.

Scope written: only `drafts/lane118_coleman_gate.py/.log/.md` +
`drafts/lane118_coleman_t8_cert.json` (exporter output). No commit,
no local Lean, no dispatch.

## Executed (twice, EXIT:0 both; log `lane118_coleman_gate.log`)

```
python3 drafts/lane118_coleman_gate.py
  gen --check            CHECK OK byte-identical (cdf94c94…ae51b)
  lane118_coleman_verify checks=74/74 failed=none
  coleman_t8_promotion --out lane118_coleman_t8_cert.json
    promoted_slice_modulo_theory=1 lean_fused_ready=1 labels_missing=0
    gate=alpha0-unit alpha0_hol_mod3=1 kernel_dim=13 cond1=1 cond2=1
    pi2=1 unconditional=1 isoUsed=0   (cert sha256 683cb932…60c2a;
    2nd run --check byte-identical path, EXIT:0)
  coleman_t8_promotion --selftest  selftest=1, 10/10 mutation checks
  true_ann_intersection --t 8
    promoted_slice_true_ann=1 ortho_vp=10 kerSigmaDim=0 cond1=1 cond2=1
```

GHA independently re-verified: run 51151868211 completed/success,
headBranch R1.H2, headSha 40163f3…, target byte-identical
lane117/lane118 fused sha256 cdf94c94…ae51b. HEAD now f764d4b;
canonical `drafts/h2_coleman_t8_promotion.lean` still absent on HEAD
(only gen_t8_promotion.py blob present) — rename/commit still owed
by coordinator per lane118_coleman.md 2-file list.

## Promotion conjunction audit (gate script, machine-counted)

| Gate | Value |
|---|---|
| fused Lean checked, sha matches PASS run | 1 |
| labels 11/11 digest-bound (`labelDigests8`) | 1 (presence only) |
| slice true-Ann modulo labelled theory | 1 |
| `T8FusedCert` instance constructed in any .lean | **0** |
| rows 87–97 discharged | **0** (11/11 OPEN in OBLIGATIONS.md) |
| row 98 (rKnown/coeffVal) present | **0** |

Cert fields (10): l1, l3, s1a, s1b, s1c, shape_theory,
annihilator_vanishes_of_stoll_t8, series_shape, p0_gate_t8,
tail_beats — all labelled hypotheses to supply; corollary consumes
only vanishes+shape, so gate/labels/cond2/ortho are provenance.
**Promotions = 0, honestly.** Next real step is not another gate
script: construct/package a cert instance (label discharge or LTS
theory-field packaging), add row 98, canonical rename+commit, then
axioms scratch + mutations on the fused file. Until an instance
exists, `promoted_slice_*=1` must never be quoted as promotions=1.

## Stale-text defects found (outside scope, not edited)

1. `coleman_t8_promotion.py` ceiling/docstring: "fused Lean
   promotion blocked on emit_fused() implementation" — false since
   lane116 emission + 51151868211 PASS. Coordinator should update
   ceiling to "blocked on cert instance / rows 87–98".
2. `lane118_coleman_verify.py` RESULT `lean_checked=0` — stale
   post-PASS (its checks are Python-only; field should read
   lean_checked_python=0 or cite run 51151868211).
3. Fused header still "UNCHECKED / promotions=0" — promotions part
   still true; UNCHECKED now false at these bytes, but header is
   generated: fix in generator + regenerate + recheck, never hand-edit.

RESULT lane118_coleman_gate run=51151868211 fused_sha256=cdf94c9457b6fac19fe0c7a0fe4f37cd5aa04273d9e684313b11b095169ae51b gen_check=OK verify74=OK t8_exporter_slice_modulo_theory=1 cert_sha256=683cb932b69a7569256f767a19bbde00fea6ba7c206333645019548865d60c2a selftest=10/10 true_ann_slice_modulo_theory=1 labels=11/11_digest_presence_only rows87_97_open=11/11 row98=0 cert_instances=0 canonical_on_head=0 stale_text_defects=3 promotions=0 true_ann_fused=0 closes=0 EXIT:0

## Friction footer
- Trouble: three artefacts say three strengths (`promoted_slice=1`,
  `lean_checked=0`, header UNCHECKED) and two are stale post-PASS;
  quoting any bare invites overclaim. Rule: promotion counts only
  from a conjunction gate naming instance+rows, never from a
  slice/exporter RESULT. Measure: gate script counts instances=0.
- Trouble: lane118_coleman* already existed from a parallel lane;
  appended gate artefacts with distinct suffix, overwrote nothing.
- Guessed: instance regex (mk/anonymous/def-typed) catches any real
  construction; a `let`/`have`-bound instance could evade it — grep
  for T8FusedCert repo-wide shows only structure+corollary, so 0 stands.
  Not verified: axioms, mutations, label mathematics.
