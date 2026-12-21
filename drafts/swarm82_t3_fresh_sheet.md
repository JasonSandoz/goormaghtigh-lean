# swarm82 2/10 — t3 fresh sheet: corrected disc bar, retroactive acceptance, G2 gated

Date: 2026-12-21. Scope ONLY this file. NO Lean/git/heavy CAS/dispatch
by author. Nothing committed/pushed/submitted. Source of record:
`drafts/swarm81_t3_kill.md` (run 50848709075 false-kill analysis,
zk/fu judgements discharged there). This is the fresh sheet its §4
requires. It **recommends** retroactive acceptance; it does not enact
it — main folds/accepts, banks the log, and only then may queue G2.
Until that fold: t3 = "G1 evidence complete, acceptance pending",
G2 inputs below are recorded-but-gated, H2 OPEN, % unchanged.

Note on prior sheets: `drafts/next_t3_disc_adjudication.md`,
`drafts/impl_t3_g2_exporter.md` §0 and `drafts/build_t3_g2_card.md`
already state the same disc correction, but word G2 as "unblocked".
That wording is superseded by swarm81 §4 + this sheet: correction
known ≠ acceptance folded. Their G2 parameters/acceptance design
stand; their dispatch permission does not, until §5 gates clear.

## 1. Corrected bar (names the two discriminants separately)

For `g = x^5+4(x^4+x^3+x^2+x+1)`, `K = Q[z]/(g)`:

| name | value | source / who computes it |
|---|---|---|
| `disc_pol = disc(g)` | `1430784 = 2^8·3^5·23` | polynomial discriminant; Lean `Polynomial.discr g` (`h2_n6_chabauty.lean:255`, factorisation :104); PARI `poldisc(g)` if ever printed |
| `disc_field = d_K` | `89424 = 2^4·3^5·23` | field discriminant; PARI `nf.disc` (`nfinit` = maximal order) |
| index `[O_K : Z[z]]` | `4` | `disc_pol = index²·disc_field = 16·89424` ✓; basis `{1,z,z²,z³/2,z⁴/2}` covolume 1/4 vs power basis predicts exactly this |

Old (wrong) bar, quoted for audit trail: probe RESULT must satisfy
`disc=1430784`, `disc_ok=(nf.disc==1430784)=1`
(`drafts/smallt_t3_probe_ready.gp:33,65`; `drafts/swarm78_t3_dispatch.md:89`;
`drafts/smallt_t3_exact.md:36`). It was internally inconsistent:
`nf.disc=disc_pol` ⇔ index 1, contradicting the same bar's zk item
(basis with halves ⇒ index 4).

**Corrected G1 acceptance bar** (all items, like-with-like):

1. RESULT present + EXIT:0, elapsed ≤ cap300.
2. `disc_field = nf.disc = 89424` (never compared to 1430784).
   If a future script prints `disc_pol=poldisc(g)`, its bar is
   `disc_pol=1430784` and `index_ok=(disc_pol==16*disc_field)`,
   as separate fields.
3. zk lattice = claimed `{1,z,z²,z³/2,z⁴/2}` (recorded basis change,
   not eyeball).
4. `clgp_order=1`, `fu_count=2`, fu unimodularly equivalent to claimed
   `u1=-3-z`, `u2=(-2-4z-4z²-z³)/2` (recorded equivalence).
5. `n2=1` (template gate); `n3`, `n23` as measured (they fix G2, §4).
6. Labels ride numbers: bnfinit GRH-rigorous until certify;
   certify=1 cite is `drafts/pari_20261219_t3_certify_toy2.log` only;
   no probe number unconditional on its own. This run does **not**
   discharge Lean `discr_g` (1430784): `nf.disc` never computed
   `disc(g)`; Sylvester route (OBLIGATIONS row 30) unchanged.

**Restated kill branch:** kill ⇔ `h_K>1`, or `n2≠1`, or
`disc_field≠89424`, or zk lattice ≠ claimed, or fu not unimodularly
equivalent. Each ⇒ no G2 on guessed amb/targets. `disc_ok=0` under
the old bar alone is not a kill item; it is the constant-type error.

## 2. Run 50848709075 vs corrected bar — retroactive acceptance

Run: kind=gp, target=`drafts/smallt_t3_probe_ready.gp`
(sha256 `9bc5314a…3103` = card pin), head
`832c958e58fd7d58674bfa9cc044cea94506be76`, gp [2,17,3], elapsed 0s,
EXIT:0. Printed: `RESULT t3_field_probe disc=89424 disc_ok=0
clgp_order=1 fu_count=2 n2=1 n3=2 n23=2`.

| corrected item | run value | verdict |
|---|---|---|
| RESULT + EXIT:0 ≤ cap300 | present, 0s | PASS |
| disc_field=89424 | 89424 | PASS (disc_ok=0 is old-bar artefact) |
| zk = claimed lattice | swarm81 §2: coords integral, det 1/4 = claimed ⇒ same lattice | PASS |
| clgp_order=1 / fu_count=2 | 1 / 2; fu=(−u2⁻¹, u1·u2⁻¹), exponent det 1 (swarm81 §2) | PASS |
| n2=1; n3, n23 measured | 1; 2, 2 (dec ef sums 5, 3+2, 2+3 ✓) | PASS |

Corroboration: `drafts/user_sigma_snippet_audit.md` §2 already had
disc 89424, signature (1,2), P₂ e=5 f=1 for the same g — the value
was known, never reconciled with 1430784 in acceptance sheets.
Prime support {2,3,23} identical for both discriminants, so
S={2,3,23} and G2 design are unaffected by the correction.

**Recommendation: accept run 50848709075 retroactively as G1 PASS
under the corrected bar; do not re-dispatch the probe.** Rationale:
the run computed exactly the intended quantities; only the comparison
constant was mistyped by type, and both manual judgements (zk, fu)
are discharged exactly in swarm81 §2. Re-running would spend a serial
slot to re-measure known values and risks a second provenance tangle.
Strict-pre-registration alternative (main's call, not recommended):
corrected script, new sha256 + re-audit note, RESULT carrying
`disc_field=`, `disc_field_ok=(nf.disc==89424)`, optionally
`disc_pol=poldisc(g)`, `disc_pol_ok=(…==1430784)`,
`index_ok=(disc_pol==16*disc_field)` — never a silent constant swap
in the old script, never re-run hoping for old-bar `disc_ok=1`.

Acceptance is main's fold, not this sheet's: fold must quote old bar,
run id, corrected bar, and this decision (accept vs re-dispatch) in
one place. Until then quote t3 numbers only with
disc_ok=0-under-old-bar / corrected-bar context in the same sentence.

## 3. Grep-fix list (main applies; author scope is this file only)

Every sheet stating `nf.disc`/probe disc = 1430784 gets the §1 names
(`disc_pol` vs `disc_field`, index 4), or a superseded-by pointer to
this sheet — not a bare 1430784→89424 edit that erases the trail.
Verified occurrences at writing:

- `drafts/smallt_t3_probe_ready.gp:33,65` — header + RESULT test.
  Dispatched script: fix only via new sha + re-audit if ever re-run;
  otherwise annotate-by-pointer, do not edit in place.
- `drafts/smallt_t3_exact.md:36` (§2 step 1 acceptance)
- `drafts/smallt_t3_probe_script.md:57`
- `drafts/t3_next_exact.md:61`
- `drafts/swarm77_smallt_t3_audit.md:25,48,53,109,112`
- `drafts/swarm78_t3_dispatch.md:89` (§4.3)
- `drafts/swarm79_t3_ready.md:107`
- Queue/status sheets quoting the bar (grep `1430784` in drafts/
  at fold time; list above is minimum, not exhaustive).

Do **not** "fix": sheets quoting 1430784 as `Polynomial.discr`/curve
discriminant (Lean `h2_n6_chabauty.lean`, OBLIGATIONS row 30) — that
value is correct as `disc_pol`. Downstream exporter `fieldDisc` must
be 89424; 1430784 may appear only labelled disc(g)/disc_pol.

Sibling sweep before any other probe dispatch: any bar of form
`nf.disc == disc(g)` at other t with index>1 false-kills identically.
Bars must state which discriminant, with index, per curve.

## 4. G2 inputs — recorded, gated (not dispatched, not unblocked)

From run 50848709075 log only (no guessing):

- t=3, S=[2,3,23], n2=1, n3=2, n23=2
- **amb = 3+n2+n3+n23 = 8**
- **targets = [2, n3−1, n23−1] = [2,1,1]**
- Norm rows 4 + local rows (2+1+1)=4 ⇒ M 8×8 square (verify in log
  header at run time, do not assume).
- Norm tests `[[-1,2,5],[-1,3],[5,23]]` per
  `drafts/impl_t3_g2_exporter.md` §1 (per-place sets; do not
  "simplify" to fixed {-1,2,5} at odd places — known bug).
- Pre-registered expectation: kerDim=1, threshold t−3=0, slack=−1,
  gate FAIL_ker_above_threshold **expected** (genus 2, rank 1; NOT
  Exact-3, no Stoll cond2/halving at t3). Expected kerDim is a
  report, never a GP assert. kerDim=0 ⇒ exporter bug, stop;
  kerDim≥2 ⇒ rank could be 2=genus, Chabauty dies, stop/re-scope.
- Acceptance bundle = RESULT + schema-v2 JSON + verifier
  (`--allow-over-threshold --require-no-omitted --expect-t 3
  --expect-primes 2,3,23`, no `--canonical`), certifyMode=2/
  certifyResult=1 from toy2 log before any unconditional wording.
  RESULT alone is not done. Cap900 frozen; EXIT:124/missing RESULT
  recorded, never extended in-slot.

## 5. Gates before G2 dispatch (all main-owned, in order)

1. **Fold this sheet**: main records retroactive-acceptance decision
   (§2) + corrected bar (§1) in status/queue docs; %/H2 unchanged
   by G1 alone.
2. **Bank the probe log**: artefact downloaded to
   `drafts/pari_20261219_t3_field_probe1.log` (absent locally at
   writing — verified; never overwrite), head sha + gp [2,17,3]
   quoted; dispatcher record (run id/kind/target/headSha/cap,
   timeout_minutes) + head `832c958…` contents/approval statement
   closed per swarm80/swarm81 §3–4. Serial-slot record likewise.
3. **Grep-fix §3** (or superseded-by pointers) in same fold.
4. **Exporter generation** per `drafts/apply_t3_exporter_gen.md`
   (schema-v2 direct; fieldDisc=89424 check; definitions-load toy;
   workflow JSON-artefact gap fixed before dispatch) — generation
   is light/local, dispatch is not authorised by this sheet.
5. **Dispatch** only then, as its own serial heavy slot, cap900,
   Jason-approved push chain for generated .gp + workflow fix.
   One heavy CAS at a time; Lean checks serialized main-only.

If main instead chooses strict pre-registration (§2 alternative),
gate 1 becomes corrected-probe re-dispatch and G2 inputs above stay
provisional until that probe passes the corrected bar — amb/targets
must then be re-derived from the new log, not carried over.

FOLD: swarm82 t3 fresh sheet — corrected bar disc_pol=1430784
(2^8·3^5·23, Lean Polynomial.discr) vs disc_field=d_K=89424
(2^4·3^5·23, nf.disc), index 4, disc_pol=16·disc_field; recommend
main retroactively accept run 50848709075 as G1 PASS (all corrected
items pass, zk/fu discharged in swarm81) with no probe re-dispatch,
grep-fix the §3 sheets by name/pointer (never bare constant swap,
never touch disc_pol quotes), bank log + close provenance; G2
inputs recorded-but-gated amb=8, targets=[2,1,1], S=[2,3,23],
expected kerDim=1/slack=−1 FAIL_ker_above_threshold — no G2 dispatch
until §5 gates clear, H2 OPEN, % unchanged.

## Friction footer

- Trouble: three sheets (`next_t3_disc_adjudication`,
  `impl_t3_g2_exporter`, `build_t3_g2_card`) correctly diagnosed the
  disc conflation but each declared G2 "unblocked" on its own
  authority, while swarm81 (later, kill-branch fold) required a
  fresh-sheet fold + banking before G2 — same facts, opposite
  dispatch permission, all live in drafts/ simultaneously. Rule: a
  diagnosis sheet never self-unlocks the next slot; unlocking
  language ("unblocked/proceed/dispatch") belongs only to the fold
  sheet that closes the pre-registered gate, and later gate sheets
  explicitly supersede earlier permission wording (done in header
  above). Measure: grep drafts/ for t3 "unblocked" at fold — zero
  un-superseded instances; G2 dispatch record cites this sheet +
  fold, not a diagnosis sheet.
- Trouble: wrong constant survived ≥5 sheets because audits checked
  arithmetic (2^8·3^5·23=1430784 ✓) not type (which discriminant
  `nf.disc` returns), and a sibling audit already had 89424
  unreconciled (swarm81 friction, carried). Rule restated for
  application: every acceptance constant carries type/source + index
  where two same-named quantities coexist; readiness audit
  cross-checks constants against any prior computed value in
  drafts/, and a bar jointly implying index 1 ∧ basis halves fails
  audit. Measure: next probe bar states disc type + index; zero
  false kills from constant-type conflation in next three dispatches.
- Guessed: nothing computational — all values/zk/fu taken from
  swarm81 exact arithmetic on the printed log; `poldisc(g)=1430784`
  is the Lean hypothesis value, not recomputed here (no CAS by
  author), flagged in §1 item 6. Banked-log absence and §3 line
  numbers verified by grep/ls at writing.
