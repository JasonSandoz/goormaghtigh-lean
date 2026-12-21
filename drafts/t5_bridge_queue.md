# t5 bridge queue — exact `gen_cond2_bridge.py` extension after prod+verifier (t4 state check included)

H2 swarm18 7/10. Queue sheet only: **no Lean, no git, no heavy CAS run
by author; nothing committed/pushed/submitted.** This file is the only
file created. Target: extend `drafts/gen_cond2_bridge.py` (currently
C7/C13/t6/t8 only) so the landed t5 prod export joins
`drafts/h2_stoll_cond2_bridge.lean` as a fifth finite-layer section,
and record t4's state without pretending t4 is in the bridge.
Precedents: `drafts/cond2_t6t8_bridge_queue.md` (emit/check/Lean
shape), `drafts/c19_bridge_queue.md` §2 (append-last ORDER,
provenance gates), `drafts/cond2_rollout_t4t5.md` §1–2 (t4 vacuity,
t5 labels), `drafts/t5_disk_pin.md` (disk/scope),
`drafts/t5_prod_sheet_predraft.md` §3–4 (acceptance gates/claim
wording — its blanks are now filled by the landed prod, §0 below).

## 0. State at writing (2026-12-20, read off disk; shas recomputed by author)

**t5 prod + verifier have landed — the bridge slot is unblocked.**

| item | value | source |
|---|---|---|
| prod RESULT | `RESULT stoll_q t=5 s=2 cond2=1 tag=q_computed depth=4 \|Y\|=4 N=900/910 stable=1 constancy=mod4 calib=1 GRH=unknown isoUsed=0`, `EXIT:0` | `drafts/halving_t5_prod_v6_n900_20261220.log` (START line: `Lmax854@1400diag T28 Np=ceil10(854+28+15)=900`) |
| prod export | `drafts/stoll_q_t5_export.json`, sha256 `ca5704858827b89aedcab00f8106fb9e7607de0cac340538925693f82a11b2c6` | author `sha256sum` |
| Q-verifier | `RESULT stoll_q_verifier t=5 s=2 rankSigma=2 cond2=1 claimed=1 excluded=0 consistent=1 ok=1`, `VERIFY_EXIT:0`, log binds export sha `ca570485…2c6` | `drafts/stoll_q_t5_verify.log` |
| Selmer | `drafts/t5_selmer_fast_v3.json`, sha256 `61e4235805c28d1de01e2512356f32f813f8b04a0e02e02e9b6ff637712c154b`; kerDim=s=2, localDim=11, d0Coords=`[0,1]`, kerSigmaDim=0, rankSigma=2, sigmaD0=`[0,0,0,0,0,0,0,0,0,1,0]`≠0, slack=0, isoUsed=0, depUsed=0, certifyMode/Result=2/1, certifyLog=`drafts/pari_20261219_t5_certify.log` | v3 JSON + `drafts/pari_20261220_t5_selmer_v3.log` RESULT (`sigma_rank=11/11 cond1=1 g0ok=1 kerEqD0=0`) |
| Selmer verifier | PASS, 0 errors, 1 warning (quadpair square-in-extension exporter-asserted; beta ∈ Im δ_v not independently rechecked) | `drafts/t5_v3_verify.log` |
| q header | t=5, **branch=`zone3`**, disk 4/0 (`y == 0 (mod 4)`), reps `[4,8,12,16,20,24,28,32]`, N_pair `[900,910]`, depth=4, constancy_at_mod=4, partition_used=null, synthetic=false, **grh=null**, iso_used=0, code_hash `82e9b5ec…e7bd` (= pinned `stoll_halving.py` sha), `selmer_json_sha256=61e42358…54b` ✓ = v3 Selmer sha | export header |
| q data | cond2=true, cond2_tag=`q_computed`, cond2_excluded_in_Y=`[]`, acceptance all true, \|Y\|=4, Y duplicate-free, 0 ∈ Y, sigmaD0 ∈ Y, `imSigmaBasis` **equals** sigma columns exactly (no RREF warning expected), testLabels = `ambient_a0..a7, ambient_a9, ambient_a10, ambient_a11` (a8 gap is data, not a typo) | export body, author-checked |
| diag (banned input) | `drafts/stoll_q_t5_diag_v6_n1400_export.json` sha256 `ad1953c9…262a`, N=1400/1410, verifier ok=1 — **diag, never bridge input, never rename to prod path** (t8/C19 precedent). The generator has no N_pair gate and would accept it; the sha pin in §2.1 is the guard | diag log/verify log |

Labels travelling with every t5 number: unconditional via
bnfcertify mode=2/result=1 (driver tag is `GRH=unknown`,
header.grh=null — quote exactly, source GRH-free status to the
Selmer certify pair); isoUsed=0, depUsed=0; disk y≡0 mod 4,
**`closed_small_t` slice only (y>2000, 4∣y), not all-y
`h_zone3_t5`**; second kernel vector UNIDENTIFIED (never label d3;
note d0Coords=`[0,1]`, so D0 is the second basis vector and the
unidentified vector is the first coordinate); exclusion set
2²−2=2 (the two excluded im-σ members are col₁ and col₁⊕col₂);
quadpair Selmer-verifier warning carried. Cond2 PASS alone closes
no curve and no slice.

**Current bridge:** `drafts/h2_stoll_cond2_bridge.lean` sha256
`2f5b94d1fadf0e16ce09c4cda329ccee6c47791a9f2305d3edc52708b8d8c231`,
curves C7/C13/t6/t8, 26 theorems, serialized check EXIT:0 +
axioms ⊆ {propext} on record
(`drafts/check_20261220_cond2_bridge_t6t8.log`,
`drafts/check_20261220_cond2_t6t8_axioms.log`). Generator sha256
`230c92641ff3c586dbf3be14cdd4ecc7875deaddec34a46f1779d8c0b3202b8c`
(A1 certifyMode/int/`"grh" in header` hardening from
`drafts/gen_cond2_bridge_patch_audit.md` Finding 1 is already in).

## 1. ⚠️ The trap: t5 branch label is `zone3`, not `A`

Both t5 JSONs carry `branch="zone3"` (Selmer top-level and q
header); t6/t8 carry `"A"`, C7/C13 `"B"`. Copying the t6 registry
row with `branch="A"` makes the emit refuse immediately
(`A1 t5 Selmer … branch='zone3' != 'A'`, then the same at the q
header). Conversely `branch="zone3"` alone silently disables every
`spec["branch"] == "A"` path t5 needs. The patch in §3 therefore
decouples the verbatim branch label (provenance, printed in the
header) from the certify-backed behaviour set. Do not edit either
JSON to say `"A"` — both shas are pinned (Selmer sha inside the q
header and verifier log; q sha inside the verify log), and
`zone3` + `closed_small_t` scope is the honest label.

## 2. Gates before emit (all must hold; any failure = stop, §6)

1. **Sha pins unchanged** (this is also the diag-export guard):
   ```sh
   cd ~/workspace/goormaghtigh-lean
   sha256sum drafts/stoll_q_c7_export.json drafts/stoll_q_c13_export.json \
     drafts/stoll_q_t6_export.json drafts/t6_selmer_fast_v3.json \
     drafts/stoll_q_t8_export.json drafts/t8_selmer_fast_v3.json \
     drafts/stoll_q_t5_export.json drafts/t5_selmer_fast_v3.json \
     drafts/h2_stoll_cond2_bridge.lean
   ```
   Require, in order: `b8e14a1b…6f3`, `c2b3d040…aa3`,
   `9a4964c4…144`, `b1567fed…4b6`, `fca3a3c1…7fb9`,
   `24c65626…f781`, `ca570485…2c6`, `61e42358…54b`,
   `2f5b94d1…231` (full values in §0 / current bridge header).
   Any change = no longer a t5-only extension; stop and re-queue.
2. Prod RESULT + Q-verifier lines of §0 still on record verbatim
   (grep the two logs; missing RESULT = failure regardless of EXIT).
3. §3 generator patch landed + §3.8 regression/mutation tests
   recorded in the slot report.
4. Selmer-only pre-checks (light, emit nothing):
   ```sh
   python3 drafts/gen_cond2_bridge.py --t5-selmer drafts/t5_selmer_fast_v3.json
   python3 drafts/gen_cond2_bridge.py --t4-selmer drafts/t4_selmer_fast_v3.json
   ```
   Require respectively
   `RESULT selmer-only t5 s=2 kerDim=2 localDim=11 d0Coords=[0, 1] depUsed=0 isoUsed=0 certify=2/1 sha256=61e42358…54b gates=PASS emitted=nothing`
   and the t4 line of §5, both exit 0.

## 3. Exact generator extension (light Python slot, disjoint from emit)

Patch `drafts/gen_cond2_bridge.py` only; no `.lean` hand-edits, no
JSON edits. Every item is required — a registry row alone either
refuses (§1) or mislabels.

1. **Registry + order.** Add:
   ```python
   "t5": dict(
       key="t5", display="t5", suffix="5", infix="t5", t=5,
       branch="zone3", local_dim=11, expected_ker_dim=2,
       tag="q_computed", grh=False, disk=(4, 0), emit_qset=True,
       vacuity=False, expected_iso_used=0, expected_dep_used=0,
       sigma_cols_note="", labels_note=" (note the ambient_a8 gap:\n    labels are data, a re-export permuting test elements must\n    change this list)",
       sigma_d0_note=": second sigma column; the other kernel\n    vector is UNIDENTIFIED (never label d3)",
       scope_note="zone3 / closed_small_t slice only (y>2000, 4|y),\n    reps 4,8,12,16,20,24,28,32; not all-y h_zone3_t5",
   ),
   ```
   Append `"t5"` **last** in `ORDER` (`c7, c13, t6, t8, t5`),
   C19-queue precedent: existing data/theorem blocks keep relative
   order, churn audit is append + header/comment diffs; header
   curve list reading "C7, C13, t6, t8, t5" is an accepted
   ordering artefact. This auto-creates `--t5`/`--t5-selmer` and
   the `zero11` def (suffix = localDim). Name-collision check:
   `zero11`, `sigmaCols5`, `sigmaD0_5`, `pi2Gamma5`, `qSet5`,
   `testLabels5` are all unused today. Update the module docstring
   canonical command/order sentence to match (t5 line after t8).
2. **Certify-backed set replaces `branch == "A"` behaviour gates.**
   Add near `ORDER`:
   `CERTIFY_BACKED = {"t5", "t6", "t8"}` — curves whose GRH-free
   status is sourced to Selmer certifyMode=2/certifyResult=1 and
   whose q export is meaningless without its Selmer file. Replace
   `spec["branch"] == "A"` / `CURVES[key]["branch"] == "A"` with
   `spec["key"] in CERTIFY_BACKED` (resp. `key in CERTIFY_BACKED`)
   at exactly these sites:
   - `validate_q` grh=null exception (keeps mode==2 +
     `type(certify_result) is int` + `"grh" in header` hardening;
     warning text unchanged);
   - `validate_q` certify-backing gate (refuse if
     certifyResult≠1 even when grh=false is written explicitly);
   - `main` q-without-`--*-selmer` A3 guard (so `--t5` alone
     refuses; C7/C13 legacy omission unchanged);
   - `data_section` GRH-free/depUsed data header (t5 prints
     `depUsed = 0`; else-branch generic header would drop the
     labels);
   - `shape_theorem` `qSet5.Nodup` conjunct (Y is duplicate-free,
     §0; without this the t5 shape is weaker than t6/t8 for no
     reason);
   - `render` `extended` flag (any certify-backed curve present ⇒
     s≤3 allCoeffs doc; t5-only emit then also uses it — true at
     s=2, and the 4-curve regression in §3.8 is unaffected).
   Also generalise the `validate_q` disk-refusal message to print
   `spec['branch']`/`spec['disk']` instead of the hardcoded
   "Branch B is 8/4, Branch A is 4/0" (refuse-path text only, no
   emitted-byte change). `ker_theorem`'s else-branch already prints
   "GRH-free input; depUsed = …" for t5 — correct here, but gate
   it on `CERTIFY_BACKED` with a generic fallback so the next
   non-certify curve cannot inherit the sentence (C19 lesson);
   emitted t6/t8 bytes must not change (§3.8 proves it).
3. **Provenance gates (new spec fields, C19 precedent).**
   `validate_selmer` returns `dep_used`/`iso_used` unchecked.
   Where `expected_iso_used`/`expected_dep_used` are set in the
   spec (t5 only for now), hard-refuse unless exact int equality
   (`type(x) is int`, bool must not pass as 0/1): t5 isoUsed=0,
   depUsed=0. In `validate_q`, if q header carries `iso_used`
   (t5: 0) it must agree. Rationale: an iso/dep status change is
   a human adjudication, never silently transcribed. Existing
   curves set neither field ⇒ behaviour unchanged.
4. **Header: t5 pending-gate + scope lines, conditional on t5.**
   In `header_text`, when `"t5" in keys`, append gate
   (numbering continues after existing gates 1–3, which stay
   verbatim):
   > `t5: stoll_q_verifier.py PASS on record (drafts/stoll_q_t5_verify.log, ok=1, binds export sha256 ca570485…2c6); generator does not assert it. Scope: zone3 / closed_small_t slice only (y>2000, 4|y), disk y≡0 mod 4, reps 4,8,…,32 — not all-y h_zone3_t5. Second kernel vector UNIDENTIFIED (d0Coords=[0,1]; never label d3). isoUsed=0, depUsed=0, GRH-free via Selmer certifyMode/Result=2/1 (drafts/pari_20261219_t5_certify.log); driver header.grh=null. Selmer verifier quadpair warning carried. S1a/S1b/S1c + Coleman assembly remain labelled obligations.`
   Emit `scope_note` as an extra frozen-inputs line for curves
   that set it (t5 only; existing curves `scope_note` absent ⇒
   no byte change). The auto-generated t5 evidence-shape line
   (`cond2_t5 (Y ∩ im σ ⊆ π₂(Γ)); S1b …`, no GRH suffix) is
   correct as-is. Note for main, optional same-slot header-only
   correction: gate 3's "t6/t8 verifier must be on record" is now
   stale (`stoll_q_t6_verify.log`/`stoll_q_t8_verify.log` both
   ok=1) — folding that in is header churn only, but then §3.8's
   byte-identical regression must be run before that edit or
   re-baselined explicitly; do not let it slip in unrecorded.
5. **Cond2 comment para for t5.** `render`'s Branch-A para
   hardcodes "s = 3 — the six non-π₂(Γ) colspace members" over
   `branch == "A"` curves. Keep that para byte-identical for
   t6/t8 and add, when t5 present, a separate para:
   `t5: Y ∩ im σ ⊆ π₂(Γ) at s = 2 — the two non-π₂(Γ) colspace members (col₁, col₁⊕col₂) are absent from Y; recorded explicitly in cond2_t5_excluded.`
   (Comment-only churn; no theorem bytes move.)
6. **t4 selmer-only registry row** — see §5; part of this patch
   so the t4 state check is a repeatable command, with an
   explicit refuse on any `--t4` q export.
7. **Nothing else changes.** A1–A6 assertion logic, templates,
   `LEGACY_FOOTERS`, atomic write, `--check` semantics untouched.
   `--allow-synthetic`/`--allow-y-missing-pi2` stay banned for
   prod emit (§6).
8. **Regression + mutation tests (light, `/tmp` copies/`--out`
   only, recorded in slot report) — all required before §4:**
   - *Regression:* patched generator, canonical 4-curve inputs
     (C7/C13/t6/t8 as in current header), `--out /tmp/…` ⇒
     byte-identical to current bridge, sha256 `2f5b94d1…231`;
     equivalently `--check` against
     `drafts/h2_stoll_cond2_bridge.lean` PASSes. This proves
     items 2–5 did not churn existing sections.
   - *Positive:* t5 baseline (`--t5` + `--t5-selmer`, `/tmp`
     out) emits, exactly one t5 warning (grh=null; **no** RREF
     warning — imSigmaBasis equals columns, §0; no Y-duplicate /
     missing-π₂ warnings).
   - *Refusals* (exit 1, `--out` untouched; mutated Selmer cases
     re-pin q header sha so the gate under test is what fires —
     patch-audit method note): t5 `grh=true`; grh=null with
     certifyMode=1; grh key deleted; branch mutated to `"A"` in
     either JSON; `--t5` without `--t5-selmer`; isoUsed=1 or
     depUsed=1 in Selmer; sigmaMatrix bit-flip (A2 vs Selmer);
     Y bit-flip putting col₁ in Y (A5 simulation); Y truncated
     (A4 missing 0/σ(D0)); diag export passed as `--t5` is
     *expected to emit* in `/tmp` (no N gate) — record that as
     the documented reason §2.1's sha pin is load-bearing, never
     run it against the real `--out`.
   - t4: `--t4-selmer` PASS (§5 line); `--t4 <anything>` refuses
     with the selmer-only message.

## 4. Emit (exact command; light Python, any agent, after §2–§3)

```sh
cd ~/workspace/goormaghtigh-lean
sha256sum drafts/h2_stoll_cond2_bridge.lean   # pre-emit: 2f5b94d1…231
python3 drafts/gen_cond2_bridge.py \
  --c7 drafts/stoll_q_c7_export.json \
  --c13 drafts/stoll_q_c13_export.json \
  --t6 drafts/stoll_q_t6_export.json --t6-selmer drafts/t6_selmer_fast_v3.json \
  --t8 drafts/stoll_q_t8_export.json --t8-selmer drafts/t8_selmer_fast_v3.json \
  --t5 drafts/stoll_q_t5_export.json --t5-selmer drafts/t5_selmer_fast_v3.json \
  --out drafts/h2_stoll_cond2_bridge.lean
echo "GEN_EXIT:$?"
```

Require exit 0 and RESULT exactly of the shape
`RESULT emitted drafts/h2_stoll_cond2_bridge.lean sha256=<new> C7(s=1,|Y|=4,d0Coords=[1]) C13(s=2,|Y|=4,d0Coords=[1, 1]) t6(s=3,|Y|=4,d0Coords=[1, 1, 0]) t8(s=3,|Y|=4,d0Coords=[1, 0, 1]) t5(s=2,|Y|=4,d0Coords=[0, 1]) warnings=7`
(6 existing warnings + t5 grh=null; any other count = stop).
Do **not** pass `--t4-selmer` in the emit command — t4 is not in
the bridge (§5) and the command must not imply otherwise.

Same slot, immediately:
```sh
python3 drafts/gen_cond2_bridge.py --check \
  --c7 drafts/stoll_q_c7_export.json \
  --c13 drafts/stoll_q_c13_export.json \
  --t6 drafts/stoll_q_t6_export.json --t6-selmer drafts/t6_selmer_fast_v3.json \
  --t8 drafts/stoll_q_t8_export.json --t8-selmer drafts/t8_selmer_fast_v3.json \
  --t5 drafts/stoll_q_t5_export.json --t5-selmer drafts/t5_selmer_fast_v3.json \
  --out drafts/h2_stoll_cond2_bridge.lean
echo "CHECK_EXIT:$?"   # require RESULT check PASS … byte-identical, exit 0
grep -nE '^theorem|^def (sigma|qSet|testLabels|zero)' drafts/h2_stoll_cond2_bridge.lean
grep -nE 'sorry|admit|native_decide|unsafe' drafts/h2_stoll_cond2_bridge.lean
```
Churn expectations: C7/C13/t6/t8 data+theorem blocks
byte-identical and in place; new material is header (curve list,
t5 frozen-input block incl. scope line, t5 warning, gate 4,
evidence-shape line), `zero11`, t5 data section
(`sigmaCols5 sigmaD0_5 pi2Gamma5 qSet5 testLabels5`), cond2
comment para, and 7 new theorems appended within their groups:
`shape_t5 cond1_t5 ker_sigma_t5_trivial sigmaD0_t5_eq cond2_t5
cond2_t5_excluded im_sigma_t5_enumeration` (26 → 33 total).
`shape_t5` must include `qSet5.Nodup` and `(allCoeffs 2).length = 4`;
`cond1_t5` RHS is `c = [false, false] ∨ c = [false, true]`.
sorry/native_decide grep hits prose only, if anything. If an
existing block moved, stop — do not hand-merge.

## 5. t4 state check (vacuous; NOT in this emit)

State, verified from landed files (rollout §1, re-read by author):
kerDim=s=1 (threshold 1, slack 0, kerDimUpper 1, kerEqD0=1),
kerSigmaDim=0 ⇒ rank σ=1, sigmaD0=`[0,0,0,0,0,0,1,0,1]`≠0,
d0Coords=`[1]`, localDim=9, branch=`zone3`, isoUsed=0, depUsed=0,
certifyMode/Result=2/1 (log `drafts/pari_20261219_t4_certify2.log`),
Selmer `drafts/t4_selmer_fast_v3.json` sha256
`5303c3648271689ef1898e58d3cc6925d41cf0dc41c548624c6a8ed55b3e8818`,
Selmer verifier PASS 0 errors / 1 quadpair warning
(`drafts/t4_v3_verify.log`). Hence im σ = {0, sigmaD0} = π₂(Γ),
exclusion set 2¹−2=0, tag `im_eq_pi2Gamma`, **no halving, no
`stoll_q_t4_export.json` exists, no disk/N question**; unconditional
on the v3 full-basis export (never quote the v2 export).

Why t4 cannot join the §4 emit by registry row alone: every
emitted curve today is built by `validate_q` from a q export
(header/N_pair/depth/Y/code_hash); even vacuous C7 has a
`q_computed_validation` export. t4 has none, by design. Adding a
t4 section needs a **selmer-only vacuity emit path** (curve dict
built from `stollSigma`: cols/sigmaD0/d0Coords/testLabels,
emit_qset=False, vacuity=True, header branch for no-q curves,
`shape_t4 cond1_t4 ker_sigma_t4_trivial sigmaD0_t4_eq
cond2_t4_im_eq_pi2Gamma`, `zero9`/`sigmaCols4`/`sigmaD0_4`/
`pi2Gamma4`/`testLabels4`) — a separate design slot with its own
mutation tests. **Recommendation: do not bundle it with t5** (two
new code paths, one serialized Lean check, muddy attribution);
t5 emit is unblocked without it.

What this patch does for t4 (§3.6): add a selmer-only registry row
so the state check is repeatable, with provenance-honest nulls —
`t4: key="t4", display="t4", suffix="4", infix="t4", t=4,
branch="zone3", local_dim=9, expected_ker_dim=1, tag=None,
grh=False, disk=None, emit_qset=False, vacuity=True,
expected_iso_used=0, expected_dep_used=0` — append `"t4"` after
`"t5"` in `ORDER`, and in `main` hard-refuse any `--t4` q export:
`A1 t4: selmer-only (vacuous im_eq_pi2Gamma, no q export); bridge section awaits selmer-only vacuity emit design — refusing`. (`tag=None`/`disk=None` assert nothing unpinned: no halving disk was ever pinned for t4; vacuity is disk-independent but the claim scope remains the zone3/`closed_small_t` slice with S1a/S1c + Coleman labelled, S1b n/a as at C7, quadpair warning carried.) State check, any time after the patch:
```sh
python3 drafts/gen_cond2_bridge.py --t4-selmer drafts/t4_selmer_fast_v3.json
# require: RESULT selmer-only t4 s=1 kerDim=1 localDim=9 d0Coords=[1]
#   depUsed=0 isoUsed=0 certify=2/1 sha256=5303c364…8818 gates=PASS emitted=nothing
```
Claim ceiling until the vacuity-emit slot lands: "t4 cond2
vacuous (`im_eq_pi2Gamma`) on v3 Selmer, verifier PASS with
quadpair warning, unconditional certify 2/1 — recorded, not yet
Lean-transcribed in the bridge; t4 not closed."

## 6. Serialized Lean check + axiom gate (MAIN AGENT ONLY)

One Lean job at a time, ever; swarm quiesced, no other heavy
GP/Sage/Lean live, free-memory preflight first. No subagent runs
this. Same slot, in order: (a) check, (b) axioms, (c) mutations
on /tmp copies only. Log names use run date; bind EXIT:0 to exact
bytes via sha256, mirroring the t6t8 logs' header shape:

```sh
cd ~/workspace/goormaghtigh-lean
pgrep -ax 'gp|lean|lake|sage' && echo "REFUSE: heavy job live"
# (a) finite-layer check — imports nothing, decide +kernel only
{ echo "file: drafts/h2_stoll_cond2_bridge.lean"
  date -u +%FT%TZ; sha256sum drafts/h2_stoll_cond2_bridge.lean
  lean --version; free -h
  start=$(date +%s); timeout 600 lean drafts/h2_stoll_cond2_bridge.lean
  echo "EXIT:$?"; echo "elapsed_seconds: $(( $(date +%s) - start ))"
} 2>&1 | tee drafts/check_$(date +%Y%m%d)_cond2_bridge_t5.log

# (b) axiom gate: concatenated copy in /tmp, repo file untouched
cp drafts/h2_stoll_cond2_bridge.lean /tmp/cond2_t5_axiom_check.lean
for thm in shape_c7 shape_c13 shape_t6 shape_t8 shape_t5 \
           cond1_c7 cond1_c13 cond1_t6 cond1_t8 cond1_t5 \
           ker_sigma_c7_trivial ker_sigma_c13_trivial \
           ker_sigma_t6_trivial ker_sigma_t8_trivial ker_sigma_t5_trivial \
           sigmaD0_c7_eq sigmaD0_c13_eq sigmaD0_t6_eq sigmaD0_t8_eq sigmaD0_t5_eq \
           cond2_c7_im_eq_pi2Gamma cond2_c13 cond2_c13_columns_excluded \
           im_sigma_c13_enumeration cond2_t6 cond2_t6_excluded \
           im_sigma_t6_enumeration cond2_t8 cond2_t8_excluded \
           im_sigma_t8_enumeration cond2_t5 cond2_t5_excluded \
           im_sigma_t5_enumeration; do
  echo "#print axioms GoormaghtighH2StollCond2.$thm" \
    >> /tmp/cond2_t5_axiom_check.lean
done
{ sha256sum drafts/h2_stoll_cond2_bridge.lean
  timeout 600 lean /tmp/cond2_t5_axiom_check.lean; echo "EXIT:$?"
} 2>&1 | tee drafts/check_$(date +%Y%m%d)_cond2_t5_axioms.log
```
(If plain `lean` is not on PATH in main's shell, use the same
binary as the t6t8 log header — Lean 4.34.1 — do not improvise a
lake build for this import-free file. Expected scale: t6t8 check
took 10s; t5 adds s=2/|Y|=4 decide checks, same order.)

Axiom expectations: all 33 theorems "does not depend on any
axioms" except `cond2_*`/`cond2_*_excluded`/`cond2_c13_columns_excluded`
may depend on `propext` only (quote as-is, never round to "no
axioms"); specifically `cond2_t5`/`cond2_t5_excluded` ⊆ {propext},
`shape_t5`/`cond1_t5`/`ker_sigma_t5_trivial`/`sigmaD0_t5_eq`/
`im_sigma_t5_enumeration` none. Red flags = stop, no claim:
`sorryAx`, `Lean.ofReduceBool`, `Classical.choice`, `Quot.sound`,
or any axiom on shape/ker/sigmaD0 theorems.

(c) Mutation sanity, same slot, /tmp copies only (proves the t5
check can fail): flip one `true` in `sigmaCols5` ⇒
`ker_sigma_t5_trivial` or `sigmaD0_t5_eq` must fail EXIT:1;
append col₁ (the excluded im-σ element
`[false,false,false,false,false,false,false,false,true,false,false]`)
to `qSet5` ⇒ `cond2_t5` must fail. Record both EXITs.

Claim wording only after §2 gates + §4 emit/check + (a) EXIT:0 +
(b) clean, labels in one sentence: "t5 cond1+cond2 finite checks
Lean-checked (decide +kernel, axioms ⊆ {propext}), q_computed,
depth=4, |Y|=4, N=900/910 stable=1, constancy=mod4, calib=1,
Q-verifier ok=1, unconditional via Selmer certifyMode/Result=2/1
(driver GRH=unknown), isoUsed=0 depUsed=0, zone3/`closed_small_t`
slice only (y≡0 mod 4), second kernel vector UNIDENTIFIED,
quadpair warning carried — finite layer only; S1a/S1b/S1c +
Coleman remain labelled, t5 not closed, t4 vacuity recorded but
not yet in the bridge." Then main updates
STATUS/plan/README/OBLIGATIONS/agents.md per standing rule.
Nothing committed/pushed/submitted without Jason approval.

## 7. Refuse / stop conditions (do not work around)

- Any §2 sha mismatch, missing RESULT/EXIT, or verifier not
  ok=1/EXIT:0: stop; in particular never substitute the diag
  export (`ad1953c9…262a`) or a renamed copy for the prod export.
- Generator REFUSE (A1–A6): report exact line to main; never
  hand-edit the `.lean`, q JSON, or Selmer JSON to make it pass.
  A branch=`zone3` refusal means §3.2 was not applied — fix the
  generator, never the JSON branch label.
- `--allow-synthetic` / `--allow-y-missing-pi2` banned for prod
  emit (dry-run only, `/tmp --out`).
- §3.8 regression not byte-identical, warnings≠7, `--check`
  drift, existing-block churn, unexpected warnings: stop before
  the Lean slot.
- Lean EXIT≠0/timeout/axiom red flag: diagnose elaboration vs
  data (A5 simulation pre-verified the data; failure is
  elaboration/decide-reducibility — fix via generator change +
  re-emit + re-check, never hand-edits or `native_decide`).
- t4 section appearing in the bridge from this slot, or any t4
  claim beyond §5's ceiling: stop-the-line (wrong code path).
- Any step requiring commit/push/submit: Jason approval first.

## Friction footer

- Slowed by: t5 looks like "copy the t6 row" until the JSONs are
  read — branch=`zone3` (not `A`) in both files, d0Coords=`[0,1]`
  (D0 second, unidentified vector first, opposite the t6/t8
  pattern), testLabels skipping `ambient_a8`, and imSigmaBasis
  exactly equal to columns (t6/t8 needed the RREF span patch).
  Each is benign, but together they mean the extension is a
  behaviour-set refactor (§3.2), not a registry row; the
  prod-sheet predraft also still reads as blanks although prod
  landed at N=900, so state had to be re-derived from logs/shas.
- Guessed: append-last ORDER + conditional header/para additions
  are the churn-minimal shape main wants (C19 precedent, not
  re-confirmed for a zone3 curve); t4 selmer-only row with
  tag/disk=None is preferable to no row (repeatable state check)
  despite adding a half-registered curve guarded by an explicit
  refuse; Lean check stays ~10s scale at s=2.
- Rule that would help: every new curve's first landed export
  gets a same-turn "bridge delta" note listing exactly the
  fields that differ from the previous curve's shape (branch
  label, d0Coords pattern, label gaps, basis presentation,
  scope) — the generator's hardcoded per-branch paths are where
  extensions actually break, and a registry-row diff hides them.
  Predraft sheets should be marked superseded in-file the turn
  their prod lands.
