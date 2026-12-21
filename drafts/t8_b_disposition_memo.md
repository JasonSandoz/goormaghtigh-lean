# t8 B1/B2 disposition — options memo for main (swarm60 7/10)

Date: 2026-12-20. Scope: this file only. No Lean/git/CAS run by
author; nothing committed/pushed/submitted. This memo decides
nothing and authorises no run, transcription, or label change:
it lays out the B1/B2 disposition options exactly as the two
source sheets leave them, for main to pick and record. No swarm
agent picks (a)/(b) below (`t8_promotion_next_exec.md` §2 item 7).

Sources (only these two; no label invented beyond them):

- `drafts/t8_promotion_next_exec.md` — sha256 at writing
  `5e323514a010cb2b76b3371599a267cf3131f23e855ae6fbfb9d78f4a5d43c5e`
  (author-recomputed). §2 item 7 is the owed-set statement;
  §2 step-3 exit and §3.2 fix where the disposition is recorded.
- `drafts/theory_fields_b1_design.md` — sha256
  `e66cfcb52e3af74622da4277a1a5df829f4f9ab9c3984c57ddc093297381ce48`
  (matches the pin in `t8_promotion_next_exec.md` §1). Design
  sheet only: "it authorises no run, no transcription, and no
  label change" (its header). §1 (strengths), §3.1/§5 (t8
  status), §4 (non-discharges), §6 (acceptance) are the parts
  bearing on t8.

Ceiling unchanged, quotable whole: "both halves landed,
promotion owed" (`t8_promotion_next_exec.md` header). Nothing
in this memo moves counts: promotions / true-Ann assemblies
= 0, curves closed by Coleman = 0, H2 open. B1/B2 disposition
is one item (item 7) of the step-3 owed set; items 1, 3, 4, 5,
6 (L1, S1a, S1b, S1c, shape pins) remain owed regardless of
which option main picks here, and C1/C2 are already routed
(C1 = fused field §3.2, C2 = `series_tail_bounds` shape, item
6) — not re-opened by this memo.

## 1. What the sources actually establish

### B1 at t8

- Two strengths, never conflated (`theory_fields_b1_design.md`
  §1): **B1-strong** (computed span *is* `K(S,2)`, defect
  δ = 0; what the σ/Stoll route needs per curve) and
  **B1-weak** (injection + defect δ ≤ honest slack B; all the
  rank-bound route needs). A B1-weak discharge must never be
  quoted where B1-strong is consumed, and vice versa.
- Design-sheet record for t8 (§3.1, §5): full `bnfcertify = 1`
  is the B1-strong, unconditional discharge route, landed at
  C7, t6, t8 (t4/t5 certify-backed); "σ consumers at these
  curves owe S1a/S1b/S1c + Coleman, not B1." Corroborating
  pins carried in `t8_promotion_next_exec.md` §1: t8 Selmer
  v3 `24c656263ccf59b92d39ab6b445c33f369e1548bf5567e4ad72a99f17de5f781`
  with certifyMode=2/certifyResult=1, isoUsed=0, depUsed=0,
  kerDim=3 (≠ Coleman `kernel_dim=13`).
- That record is **not a disposition**: the design sheet
  authorises no label change, and `t8_promotion_next_exec.md`
  §2 item 7 states main must still record the disposition in
  the step-4 header — "silence is not a disposition."
- Non-discharges that bound what either option may claim
  (`theory_fields_b1_design.md` §4): finite Lean checks of
  exported tables, verifier PASS logs, φ full rank alone,
  Slot V clean shape alone, uncertified `clgpOrder = 1` /
  `fuCount = t−1`, neighbouring curves' discharges. None of
  these may be cited as the B1 basis under either option; the
  only t8 basis on record is the full-certify route above.
- Acceptance shape for any B1 claim (§6): curve, S, strength
  (weak/strong), delta budget vs honest B, route, and every
  conditional hypothesis named in the same sentence;
  OBLIGATIONS row split by strength and curve, never
  wholesale. A discharge recorded without strength or budget
  "reverts to 'provisional' on sight."

### B2 at t8

- `t8_promotion_next_exec.md` §2 item 7, whole of the record:
  "**B2**: no t8-specific value in any source read; main names
  it with an OBLIGATIONS row or records not-applicable with
  reason."
- `theory_fields_b1_design.md` does not supply a t8 B2 value
  or statement. It mentions B2a in other contexts (§0:
  "exported rows = local conditions"; §3.4 iso-completion
  rows "ALGEBRAIC-B2a-flagged"; §6 acceptance listing "B2a
  iso/[269] flags"). **This memo does not equate B2 with
  B2a**: no source read states that identity, and inventing
  it would be inventing a label. If main intends B2 = B2a (or
  B2 ⊃ B2a, or distinct), that identification itself is part
  of the disposition main records, with its OBLIGATIONS row.
- Consequence: unlike B1, there is no design-sheet record to
  cite for B2. Any B2 disposition is main-supplied text from
  scratch (name + statement + row), or a reasoned
  not-applicable record. Borrowing a neighbour curve's B2
  handling by analogy would violate the same no-analogy rule
  the B1 sheet states for B1 (§1, §4) — flagged here as a
  routing caution, not as a B2 fact.

## 2. B1 options (main picks one; both are recordable now)

### Option B1-(a): B1 not-owed at t8, citing design sheet + certify pin

Record in the step-4 file header (and fused field doc
comment, §3.2 citation order includes "B1/B2 disposition"):
B1 not-owed at t8, on the basis of
`theory_fields_b1_design.md` §3.1/§5 (B1-strong discharged
unconditional at t8 via full bnfcertify=1) plus the certify
pin (Selmer v3 sha above, certifyMode=2/certifyResult=1,
isoUsed=0). To satisfy §6 acceptance, the recorded sentence
should name: curve t8, strength B1-strong, δ = 0 (not a
budget vs slack — strong is not weak with delta silently 0,
§2 note 2), route full certify, unconditional (no GRH label
imported — cf. S1a note in `t8_promotion_next_exec.md` §2
item 3), and that σ consumers still owe S1a/S1b/S1c +
Coleman. S must be the exporter's S_fin named in the header
(§2 note 4): a B1 record for one S does not transfer to an
enlarged S.

- Cost: one header paragraph + doc-comment citation; no new
  field in the fused structure; no OBLIGATIONS row for a B1
  field (but see §4 below on recording the disposition
  itself).
- Risk if misrecorded: quoting the design sheet as if it
  *were* the disposition (it authorises no label change), or
  dropping strength/S/δ from the sentence, which §6 treats as
  a ceiling-drop defect. Also: (a) covers B1-strong for the
  σ consumer at t8 only; it says nothing about B1-weak
  consumers elsewhere (§5: B1-weak discharged at no curve)
  and must not be quoted at neighbours.
- Precondition main verifies before recording: certify pin
  still matches §1 hashes at step-4 generation time (drift
  = STOP, `t8_promotion_next_exec.md` §1, the one adjudicated
  bridge fold excepted); the S named is the exporter's.

### Option B1-(b): B1 carried as a labelled field, with OBLIGATIONS row

Main supplies the field text (invent no labels: main writes
it), an OBLIGATIONS row is created at structure creation,
and the fused field doc comment cites it by name
(`t8_promotion_next_exec.md` §2 preamble, §3.2). If main
adopts the design sheet's shape, the field is stated against
abstract ambient data with injection and defect as separate
fields, delta a parameter (not existentially hidden), true
ambient abstract, S in the statement, no GRH in the field
type (`theory_fields_b1_design.md` §2); B1-strong is its own
field (`AmbientExhausts` in that sheet's guessed vocabulary —
names there are explicitly guessed, main pins final names),
not B1-weak with delta set to 0. The leaf is then
conditional on B1 until a discharge proof lands, and labels
travel in the same sentence as any claim the field supports.

- Cost: field statement + OBLIGATIONS row now; a discharge
  obligation carried explicitly (even though the certify
  record suggests the discharge exists mathematically, no
  Lean instance exists — §5: "No Lean instance exists; certs
  currently omit B1 deliberately with an OBLIGATIONS row").
  Assembly corollary and any quotable pass sentence must
  carry the B1 label until discharged in-Lean.
- Benefit: maximally conservative; the conditionality is
  machine-visible in the leaf statement rather than resting
  on a header citation; matches how C1 (fused field) is
  already handled; gives the first B1 field instance a home
  if main wants the t8 file to be that consumer (the design
  sheet expected φ prototype t10 or a rank-bound leaf first
  — main overriding that expectation is a recorded decision,
  not drift).
- Risk if misrecorded: field filled by transcription of
  tables, which "makes a leaf conditional while looking
  proved" (§0); vacuous Prop; delta existentially hidden so
  the leaf looks closed at any budget (§2 note 2).

### Not options for B1

- Silence / deferral past step 3: step-3 exit requires the
  B1/B2 disposition drafted and pinned verbatim in the step-4
  header (`t8_promotion_next_exec.md` §2). Deferring B1 while
  proceeding to step 4 is not a disposition.
- Citing finite checks, verifier ok=1, or a neighbour's
  discharge as the B1 basis (§4 non-discharges; §2 preamble:
  "none is discharged by a finite check, verifier ok=1, or a
  neighbour").
- Recording B1-weak language for the σ consumer, or
  B1-strong language without the certify basis (§1).

## 3. B2 options (main picks one; both need main-supplied text)

### Option B2-(i): main names B2 at t8, with OBLIGATIONS row

Main writes the B2 statement/value for t8 (no source read
supplies one), creates the OBLIGATIONS row at structure
creation, cites it by name in the fused field doc comment,
and pins the text verbatim in the step-4 header. If the
intended content is the B2a material mentioned in
`theory_fields_b1_design.md` (§0/§3.4/§6), main states that
identification explicitly in the disposition; this memo does
not assume it. If B2 as named is a labelled field, the same
rules as B1-(b) apply: never vacuous, never discharged by
finite check/verifier/neighbour, label travels with claims.

- Cost: main authors text with no template on record; if it
  becomes a field, the leaf carries it until discharged.
- Benefit: nothing silently dropped; B2's status at t8 is
  explicit whichever way it resolves later.

### Option B2-(ii): B2 recorded not-applicable at t8, with reason

Main records in the step-4 header (and doc comment citation)
that B2 is not-applicable at t8, **with the reason stated**
(`t8_promotion_next_exec.md` §2 item 7). The reason is the
substance: it must be checkable against the t8 pins (e.g.
whatever property of the t8 export/route makes B2 vacuous
or out of scope — main supplies it; this memo invents no
candidate reason, since no source read states what B2 is at
t8). A bare "N/A" without reason is silence under another
name and fails the same test as B1 silence.

- Cost: one header paragraph; no field, no row for a field
  (disposition itself still recorded, §4).
- Risk: if the reason later proves wrong or S/route changes,
  the N/A record is stale and B2 re-opens as owed — the
  record should therefore name the pins/route facts it rests
  on, so drift re-triggers review (same discipline as the
  §1.1 bridge-fold adjudication: scoped to exactly the
  evidenced case).

### Not options for B2

- Silence, or treating the absence of a t8 B2 value in
  sources as itself the disposition.
- Importing B2a flags from other curves/contexts as the t8
  B2 disposition without main stating the identification.
- Deferring past step-3 exit while proceeding to step 4
  (same exit criterion as B1).

## 4. Recording checklist (whichever options main picks)

Step-3 exit (`t8_promotion_next_exec.md` §2): B1/B2
disposition drafted, OBLIGATIONS rows drafted (for any field
carried; for not-owed/N/A records, the disposition text
itself pinned so it is citable), all pinned verbatim in the
step-4 file header. Concretely, main's record should make
each of these checkable in one place:

1. B1: option (a) or (b); if (a), citation
   `theory_fields_b1_design.md` §3.1/§5 + certify pin +
   strength B1-strong + δ = 0 + S named + unconditional +
   S1a/S1b/S1c + Coleman still owed; if (b), field name/
   statement + OBLIGATIONS row + strength named.
2. B2: option (i) or (ii); if (i), statement/value +
   OBLIGATIONS row (+ B2/B2a identification if intended); if
   (ii), not-applicable + reason + pins the reason rests on.
3. Fused field doc comment cites the B1/B2 disposition in
   the §3.2 citation order; labels travel in the same
   sentence as any claim they support.
4. No claim sentence quotes B1-weak where B1-strong is
   consumed, a neighbour's discharge, or a §4 non-discharge
   as basis.
5. If either disposition cannot be stated exactly, promotion
   pauses at that gate; finite layers remain valid as finite
   data (`t8_promotion_next_exec.md` §2 step-3 exit, §6
   routing via exec sheet). Pausing is a logged outcome, not
   a failure to decide silently.

Decision criteria main may weigh (not a recommendation; no
swarm agent picks): whether the t8 promotion file should
carry machine-visible conditionality for B1 despite the
certify record (favours (b)), or rest on the pinned certify
citation as S1a already rests on isoUsed=0 (favours (a));
whether B2 has content at t8 that a field must carry
(favours (i)) or a pin-checkable reason it does not apply
(favours (ii)). Either pairing — (a)/(b) × (i)/(ii) — is
recordable under the sources; the defect cases are silence,
strength conflation, and unreasoned N/A, not the choice
itself.

## Friction footer

- Trouble: B1 arrives with a design-sheet record that reads
  like closure ("B1-strong discharged unconditional at t8")
  while explicitly authorising no label change, and B2
  arrives with no t8 content at all — opposite temptations:
  treating B1 as closed by citation, and treating B2's
  absence as closure. Rule applied: both are presented as
  main-owned dispositions with the record quoted as record;
  B1 options are exactly the two named in
  `t8_promotion_next_exec.md` §2 item 7, B2 options exactly
  its two named routes, and silence/unreasoned-N/A named as
  non-options for both. Expected effect: main's pick, once
  recorded, is the disposition; no label drops between
  sheets.
- Trouble: `theory_fields_b1_design.md` mentions B2a in
  passing, inviting a memo to quietly set B2 := B2a and
  manufacture a t8 B2 statement from other curves' flags.
  Rule applied: B2/B2a identification is flagged as
  unstated in sources and left as part of main's recorded
  disposition; no B2 content, value, or N/A reason invented.
  Expected effect: if B2 ≠ B2a, nothing here needs retracting;
  if B2 = B2a, main's record says so in one citable place.
- Trouble: an options memo for a decision the sources reserve
  to main tempts a recommendation that pre-picks (a)/(b).
  Rule applied: options presented with costs/risks/
  preconditions and decision criteria, no pick made.
  Expected effect: main decides on the criteria that matter
  (machine-visible conditionality vs pinned citation), and
  the step-4 header records a decision, not a swarm default.
- Guessed: nothing about B1/B2 content. Measured by author:
  sha256 of both source sheets (B1 design matches its §1
  pin; promotion sheet recomputed above). Inherited: all
  B1 strengths/routes/status and the B2 owed-set wording,
  from the two sources cited; stale on the next landing
  touching certify pins, S, or either sheet.
