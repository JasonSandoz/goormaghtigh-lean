# swarm81 2/10 — t3 disc mismatch (run 50848709075): kill-branch fold

Date: 2026-12-21. Scope ONLY this file. NO Lean/git/heavy CAS/dispatch
by author; light `gh run view --log` + exact rational arithmetic on the
printed basis/units only. Nothing committed/pushed/submitted.
**No re-dispatch is authorized or recommended by this sheet.**

## Verdict up front

- Run 50848709075 (kind=gp, target=`drafts/smallt_t3_probe_ready.gp`,
  head `832c958e58fd7d58674bfa9cc044cea94506be76`, gp [2,17,3],
  elapsed 0s, EXIT:0) printed
  `RESULT t3_field_probe disc=89424 disc_ok=0 clgp_order=1 fu_count=2
  n2=1 n3=2 n23=2`. By the pre-registered bar
  (`drafts/swarm78_t3_dispatch.md` §4.3/§5, `drafts/smallt_t3_exact.md`
  §2 step 1) this is formally the **kill branch**: disc mismatch ⇒ no
  G2 Selmer on guessed amb/targets, slot spent, do not re-run as-is.
- Root cause is now identified, and it is **not** a wrong field,
  polynomial, or basis: the acceptance constant conflates two
  different discriminants.
  - `1430784 = 2^8·3^5·23` is the **polynomial discriminant**
    `Polynomial.discr g` — exactly what Lean's
    `ChabautyHypotheses.discr_g` states (`h2_n6_chabauty.lean:255`).
  - `89424 = 2^4·3^5·23` is the **field discriminant** `d_K`, which is
    what PARI `nf.disc` returns and what the probe printed.
  - Ratio `1430784 / 89424 = 16 = 4^2`, i.e.
    `disc(g) = [O_K : Z[z]]^2 · d_K` with index `[O_K : Z[z]] = 4` —
    precisely what the claimed integral basis
    `{1, z, z², z³/2, z⁴/2}` (two halves, covolume 1/4 vs the power
    basis) predicts. The probe result is the *expected* value under
    the project's own basis claim; the probe's `disc_ok` test was
    written against the wrong discriminant.
- Corroboration already on disk: `drafts/user_sigma_snippet_audit.md`
  §2 independently records, for the same
  `g = x^5+4(x^4+x^3+x^2+x+1)`, "`nf=nfinit(g)`, disc 89424,
  signature (1,2), P_2 unique above 2, e=5, f=1, pi_2 = z^3/2`" —
  matching this run's `dec p=2 n=1 ef=[[5,1]]`. The 89424 was known;
  the acceptance sheets never reconciled it with 1430784.
- Consequence: every other G1 acceptance item passes (below), and the
  two owed manual judgements (zk, fu) are discharged exactly in this
  sheet. But pre-registration discipline still binds: **G2 is not
  unlocked by this sheet.** Main must first fold a fresh sheet that
  corrects the bar and adjudicates whether run 50848709075 is accepted
  retroactively under the corrected bar (recommended — the evidence is
  complete) or a corrected probe is re-dispatched. Until that fold,
  t3 status = "G1 evidence complete, acceptance pending corrected
  sheet", H2 OPEN, % unchanged. Labels ride all numbers: bnfinit
  GRH-rigorous until certify; certify=1 cite is
  `drafts/pari_20261219_t3_certify_toy2.log` only; no probe number is
  unconditional on its own.

## 1. The mismatch, item by item

Probe script (`drafts/smallt_t3_probe_ready.gp:51,65`, sha256
`9bc5314a…3103` = card pin, so no local-edit explanation):
`g=x^5+4*sum(i=0,4,x^i)`, `nf=nfinit(g)`, RESULT tests
`nf.disc==1430784`. `nfinit` returns the maximal order: `nf.disc` is
`d_K` by definition, and `nf.zk` is an integral basis of `O_K`, not
the power basis. Expecting `nf.disc = disc(g)` is expecting
`[O_K : Z[z]] = 1`, contradicting the claimed basis with halves that
the same acceptance list (§4.4) requires. The bar was internally
inconsistent: disc=1430784 and zk={1,z,z²,z³/2,z⁴/2} cannot both hold.

Arithmetic (exact, checkable by hand):
- `disc(g) = 2^8·3^5·23 = 1430784` (Lean layer-1 factorisation
  `h2_n6_chabauty.lean:104`; the value itself is the layer-2 field
  `discr_g`, still a hypothesis to discharge by Sylvester determinant
  — this run does not discharge it, see §3).
- `d_K = 2^4·3^5·23 = 89424`. Only the 2-part moves (2^8→2^4): the
  index is a power of 2, consistent with denominators only at 2 in
  the basis. Prime support is unchanged: {2,3,23} either way, so
  S={2,3,23} and the G2 ambient design are unaffected.
- Sign: signature (1,2) ⇒ sign(d_K)=(-1)^2=+1, matching both positive
  values; no sign discrepancy hides in the ratio.
- Index from basis: claimed basis vs power basis is diagonal
  (1,1,1,1/2,1/2), determinant 1/4, so
  `d_K = disc(g)·(1/4)^2 = disc(g)/16`. ✓ exactly the observed ratio.

## 2. Rest of the run vs the bar (all pass)

From the run log (`gh run view 50848709075 --log`, slot.log lines):

- `disc=89424 zk=[1, x+1, 1/2*x^4+3/2*x^3,
  1/2*x^4+2*x^3+2*x^2+2*x+2, 1/2*x^3+x^2-x]`
- `dec p=2 n=1 ef=[[5,1]]`; `dec p=3 n=2 ef=[[3,1],[2,1]]`;
  `dec p=23 n=2 ef=[[2,1],[1,3]]` (e·f sums: 5, 3+2, 2+3 ✓)
- `clgp=[1, [], []]` ⇒ clgp_order=1 ✓ (h_K=1, GRH-rigorous label)
- `fu_count=2` ✓; `n2=1` ✓; elapsed 0s ≤ cap300 ✓; EXIT:0 + RESULT ✓
- Derived G2 inputs (only usable after the §4 fold):
  n3=2, n23=2 ⇒ amb=3+n2+n3+n23=8, targets=[2, n3−1, n23−1]=[2,1,1].

### Manual judgement 1 — zk (discharged)

PARI zk in claimed-basis coordinates {1,z,z²,z³/2,z⁴/2}:
(1,0,0,0,0), (1,1,0,0,0), (0,0,0,3,1), (2,2,2,4,1), (0,−1,1,1,0) —
all integral, so PARI's lattice ⊆ claimed lattice. Determinant of
PARI zk vs power basis = 1/4 (exact rational computation), equal to
the claimed basis determinant 1/4; inclusion + equal covolume ⇒
**same lattice**. zk matches the claim, not merely up to an unrecorded
basis change — the change is recorded above.

### Manual judgement 2 — fu (discharged)

Claimed u1=−3−z, u2=(−2−4z−4z²−z³)/2. PARI fu, exact identities in
K=Q[z]/(g) (verified by exact rational polynomial arithmetic mod g):
- `fu[1] = 1/2*x^4+3/2*x^3+x+1 = −u2^{-1}`
- `fu[2] = x^4+5/2*x^3−x^2+2*x+1 = u1·u2^{-1}`

Exponent matrix [[0,1],[−1,−1]] has determinant 1 (unimodular), so
{fu[1],fu[2]} and {u1,u2} generate the same free unit group up to
torsion. fu matches the claim with recorded equivalence, as §4.4
required.

## 3. What this run does NOT establish

- It does not discharge Lean `discr_g` (polynomial discriminant
  1430784): `nf.disc` never computed `disc(g)`. If main wants the
  probe to also witness `disc(g)`, a corrected script must print
  `poldisc(g)` as a separate field — that is a new script/sha, not a
  reinterpretation of this log. (The Sylvester-determinant route in
  OBLIGATIONS row 30 remains the Lean-side discharge either way.)
- It does not by itself unlock G2, change any %, or close t3/H2.
  Expected G2 outcome is unchanged: FAIL_ker_above_threshold,
  kerDim=1, slack=−1 pre-registered; no Exact-3/Stoll at t3.
- Banked-log debt stands: `drafts/pari_20261219_t3_field_probe1.log`
  was still absent locally at this check; the artefact (965 B,
  not expired at swarm80 check) must be downloaded and banked under
  that name (never overwrite) by main, with head sha + gp version
  quoted. Dispatcher record (run id/kind/target/headSha/cap,
  timeout_minutes input) is likewise still owed per swarm80.

## 4. Fresh-sheet requirements before any re-dispatch / G2

A fresh sheet (main-authored or main-accepted) must, in one fold:

1. **Name the two discriminants separately everywhere:**
   `disc_pol = disc(g) = 1430784 = 2^8·3^5·23` vs
   `disc_field = d_K = 89424 = 2^4·3^5·23`, index 4, relation
   `disc_pol = 16·disc_field`. Grep-fix every sheet that states
   `nf.disc`/probe disc = 1430784 (at minimum:
   `drafts/smallt_t3_probe_ready.gp` header + RESULT test,
   `drafts/smallt_t3_exact.md` §2.1, `drafts/smallt_t3_probe_script.md`,
   `drafts/t3_next_exact.md`, `drafts/swarm77_smallt_t3_audit.md`,
   `drafts/swarm78_t3_dispatch.md`
   §4.3, `drafts/swarm79_t3_ready.md`, queue sheets quoting the bar).
   Sheets quoting 1430784 as `Polynomial.discr`/curve discriminant
   (Lean file, OBLIGATIONS row 30) are correct and must not be
   "fixed" to 89424.
2. **Adjudicate retroactive acceptance explicitly.** Recommended:
   accept run 50848709075 as G1 PASS under the corrected bar
   (disc_field=89424, all other items §2 above, zk/fu judgements
   recorded here), bank the log, and queue G2 cap900 as its own
   serial slot with amb=8, targets=[2,1,1] from this log. Rationale:
   the run computed exactly the intended quantities; only the
   comparison constant was mistyped by type. If main instead holds
   strict pre-registration, the re-dispatch must use a corrected
   script (new sha256 + re-audit note) whose RESULT carries
   `disc_field=`, `disc_field_ok=(nf.disc==89424)`, and optionally
   `disc_pol=poldisc(g)` with `disc_pol_ok=(…==1430784)` and
   `index_ok=(disc_pol==16*disc_field)` — never a silent constant
   swap in the old script, and never re-run hoping for disc_ok=1
   under the old bar.
3. **Restate the kill branch correctly:** kill = h_K>1, n2≠1,
   disc_field≠89424, zk lattice ≠ claimed, or fu not unimodularly
   equivalent — each still ⇒ no G2 on guessed amb/targets.
4. **Close the provenance debts** from swarm80 for this run
   (dispatch record, banked log, head `832c958…` contents/approval
   statement) in the same fold; quote clgp/fu/n2 only with the
   disc correction in the same sentence until the fold lands.
5. **Sweep sibling probes for the same conflation** before their
   dispatch: any acceptance bar of the form `nf.disc == disc(g)`
   at other t (where index>1) will false-kill identically. Bars must
   state which discriminant, with index, per curve.

Until items 1–4 land: no G2 dispatch, no probe re-dispatch, t3
numbers quoted only with `disc_ok=0`-under-old-bar / corrected-bar
context.

FOLD: t3 run 50848709075 is a false kill — acceptance bar conflated
polynomial disc 1430784 (Lean discr_g) with field disc d_K=89424
(nf.disc), ratio 16=index² (index 4, basis halves); all other G1
items pass, zk lattice = claimed and fu = (−u2⁻¹, u1·u2⁻¹) exactly,
amb=8/targets=[2,1,1] derivable; G2 stays locked until a fresh sheet
corrects the bar everywhere, adjudicates retroactive acceptance
(recommended) vs corrected re-dispatch, and banks the log — no
re-dispatch as-is, H2 OPEN, % unchanged.

## Friction footer

- Trouble: the wrong constant survived at least five sheets
  (probe script → exact queue → audit → dispatch card → readiness)
  because each copied the bar from its predecessor and the audit
  checked arithmetic (2^8·3^5·23=1430784 ✓) without checking type
  (which discriminant `nf.disc` returns); meanwhile a sibling audit
  already had disc=89424 on disk, unreconciled. The bar was even
  self-contradictory (disc=1430784 ∧ basis with halves), which no
  sheet flagged. Rule: every acceptance constant carries its type/
  source (`nf.disc`=field disc, `poldisc`=polynomial disc, index
  stated) and readiness audits cross-check constants against any
  prior computed value for the same object in drafts/, not only
  against the predecessor sheet; a bar whose items jointly imply a
  contradiction (index 1 ∧ halves in basis) fails audit. Measure:
  next probe bar states disc type + index; zero false kills from
  constant-type conflation in the next three dispatches.
- Trouble: pre-registration did its job (kill branch fired, no G2 on
  guessed inputs) but the queue now risks the opposite error —
  silently editing 1430784→89424 and declaring PASS without a fold,
  which would erase the audit trail. Rule: corrected bars land via a
  fresh sheet that quotes the old bar, the run that tripped it, and
  the retroactive-acceptance decision; constants are never edited
  in place in a dispatched script (new sha + re-audit). Measure:
  fold sheet exists before G2 dispatch; git-diff of the probe script
  shows no unrecorded constant change.
- Guessed: nothing computational — ratio/index/zk/fu are exact
  arithmetic on the printed log values; `poldisc(g)=1430784` is taken
  from the Lean hypothesis statement, not recomputed here (no CAS),
  and is flagged as such in §3.
