# swarm116 lane 4 — Coleman t8 fused emission: exact sequence (prep only)

Date: 2026-12-21. Light read-only audit; this note is the only write.
No edit/git/Lean/GHA/CAS run. Sources: `drafts/swarm116_next_critical.md`
lane 4, `drafts/swarm116_coleman_t8_labels_prep.md` (lane 3),
`drafts/gen_t8_promotion.py`, `drafts/t8_promotion_exec.md` §§3–6,
`drafts/swarm96_coleman_t8_instance_spec.md` §§1–3,6,
`drafts/swarm108_coleman_t8_promotion_audit.md` gates 3–6,
`drafts/swarm112_coleman_next.md` steps B–E,
`drafts/ColemanTrueAnnihilator.lean`, `.github/workflows/heavy-slot.yml`.
H2 OPEN, `true_ann=0`, promotions=0, t8 not closed, nothing uploadable.

## 0. Gate state re-verified this slot: lane 4 must not start

- `gen_t8_promotion.py` (sha256 `5acbd8f1…117b`) lines 150–164: all 11
  `MAIN_LABELS`/`MAIN_DECISIONS` entries still `None` (read this slot).
  So `labels_missing=11`, `lean_fused_ready=0`; lane 3 (main adopts/
  edits/dated-STOPs the 11 texts + rKnown fold + OBLIGATIONS rows,
  lane-3 prep sheet) has not flipped. Any emission work before the
  flip `lean_fused_ready=1 labels_missing=0` (light check RESULT,
  pins unchanged) is out of order; a partial flip = STOP.
- Gate-2 numerals are no longer blockers and must be used as banked,
  not re-derived: m=374 (`swarm109_coleman_mpin.py` header RESULT
  EXIT:0, consumed classes only, m±1 and #C₈(F₃)=6 trap fail as
  required), vKnownDim=6, jetRank=1 (`swarm99` result, mutations
  19/19). swarm96's "NO SOURCED VALUE" for m/vKnownDim is superseded.
  Remaining gate-2 remainders ride the emission header: rKnown=1
  folded disposition (no separate field; bare D0≠0 insufficient) and
  coeffVal dummy-0 labelling (v₃(c₀)=∞ has no Nat value, consumed
  nowhere, never quoted as v₃(c₀)).
- Banked finite layer: `drafts/h2_coleman_t8_finite.lean` sha256
  `ba005bcd…3a78`, Check A EXIT:0 on record (swarm108 item 4; not
  re-run here). Fused target `drafts/h2_coleman_t8_promotion.lean`
  (generator default `--out`) does not exist yet.
  `drafts/ColemanTrueAnnihilator.lean` sha256 `bea56a38…5cf`
  (interface only, no imports, `TrueAnnihilatorPackage` at :341,
  consumption theorems `package_at_most_e_zeros` :371 /
  `package_true_jet` :392) is still UNCHECKED; its check is part of
  step 3 below, and any interface byte change re-owes it.

## 1. Step B — implement `emit_fused()` + emission (1 light coding slot, after flip)

Implementation traps in the current generator, verified by reading:

1. `emit_fused()` (:543–564) refuses **unconditionally** — it computes
   `missing` but never branches on it being empty, and returns nothing.
   Filling the 11 labels only empties the refusal's owed list.
2. `main()` writes `emit_finite()` regardless of mode; `--check`
   likewise only ever regenerates the finite layer. The fused path
   must return its text and `main()`/`--check` must branch on mode,
   or `--check` will silently certify the wrong artefact.
3. `FORBIDDEN` substring scan (in `emit_finite`) includes `sorry`,
   `axiom`, `ColemanLogCertA3`, `genCount`. The swarm110 label texts
   contain all four in prose (counted this slot: 1 each). Embedding
   labels verbatim in the emitted Lean therefore trips the scan.
   Main must pin one of: (a) labels cited by name/OBLIGATIONS row in
   doc comments, full text stays in the generator; or (b) scan scoped
   to code with comments excluded, recorded in the header. Silently
   dropping entries from `FORBIDDEN` is a shape defect.

Emission content, exact (exec §3.3 + swarm96 §§1–3 + swarm108 gate 3):

- Refuse-to-emit asserts first, all before any write (existing
  `verify_pins` 18 pins + `validate_coleman`/`validate_selmer_q`
  already run in `main()`; drift = STOP, never edit a pin to fit);
  atomic write; `--check` byte-identical; deterministic, hashes only.
- Finite layer byte-identical to the banked layer above (length-14
  `alphaFull8`/`d0LogRow8`, shadow c=19980 mod 3¹⁰ raw dot only,
  pivot 44465, α₀-unit, lead coeffs [0,±1]); any finite-byte change
  re-owes Check A before Check B (exec §4).
- Fused field `annihilator_vanishes_of_stoll_t8` + `p0_gate_t8`
  alongside (names per swarm110 decisions 7–8, if adopted as drafted):
  exact α asserted, not constructed in Lean from the shadow; doc
  comment cites in order t8_exact_lift §§2–4 (L1–L3, L2 pointers),
  S1a/S1b/S1c, cond2 `q_computed` prod N=1280/1290 verifier ok=1,
  unconditional via certify, isoUsed=0/depUsed=0, shape pins, P0
  α₀-unit disjunct record, rKnown citation, coeffVal dummy-0 note.
  Never a vacuous `Prop`, never a bare mod-3¹⁰ congruence field,
  never a c_e-polygon/j0 claim, one a₀=1 normalisation throughout.
- **Two** `TrueAnnihilatorPackage` terms, one per gate disk
  (`known_y0_W1` c₁=+1, `known_y0_W-1` c₁=−1); one package for both
  disks is a misquote. Numerals in structure order:
  t=8 p=3 g=7 rSel=3 rKnown=1 delta=0 deltaR=2 vKnownDim=6 e=1
  jetRank=1 gateE=1 V=0 m=374, `GateKind.alpha0Unit`, coeffVal with
  dummy-0 labelled. 15 Prop parameters (DescentBound, DeltaUnitZero,
  DeltaClassLe, LogKernel, ExtensionByM, DiskIdentity, KnownPointC0,
  ZeroPointC0, CantorPrecision, FullBasisExported, JetRankComputed,
  ExistsTrueJet, Shape, TailValuation, AtMostEZeros), each a concrete
  named definition — grep emission for `:= True` / `trivial` fills as
  a named check; any hit = shape defect, stop and reprice.
- Build mechanism per adopted `build_mechanism` decision (drafted:
  standalone copy, no cross-file import). If standalone, the interface
  structure/theorem bodies are copied into the fused file and the
  header says so; the standalone `ColemanTrueAnnihilator.lean` check
  in step 3 is then a separate artefact, not a substitute. Do not
  paste "standalone" and import anyway (swarm110 decision 10).
- Forbidden in emission: sorry/admit/axiom/native_decide/macro/
  syntax/elab/attribute/#-commands, wholesale `import Mathlib`
  (minimal imports only), length-7 log-cert truncation, `genCount=0`
  vacuous fill, weighted shadows 49707/11880, hand-copied tables,
  second kernel row without its own C1, kerDim=3 as a rank bound.
- Evidence owed from this step: emitted file + sha256, generator
  `--check` byte-identical EXIT:0, `:= True` grep clean, RESULT line
  naming the target path (lane-4 brief: target named in its RESULT).
  Emission that succeeds only by weakening an adopted label voids
  lane 3.

## 2. Step C — Lean check, Check B (1 main serialized slot or 1 GHA heavy slot)

- Local: main only, swarm quiesced, mem gate B+D logged at launch
  minute; or GHA per-target slot (standing approval). Either way the
  artefact must carry RESULT + EXIT; missing either = unchecked
  (phi-t10 precedent), never "probably fine".
- GHA shape (main dispatches; not dispatched here):
  `gh workflow run heavy-slot.yml --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2`
  with kind=lean, target=`drafts/h2_coleman_t8_promotion.lean`,
  oai=false. Precondition: generator + emitted file committed/pushed
  on that ref (workflow refuses a target absent on the ref, EXIT:2;
  wrong-ref runs are vacuous). slot.log must show head sha, target,
  Lean 4.34.1, elapsed, `EXIT:0`, RSS (`/usr/bin/time -v` is built in).
- Interface file check in the same step: separate target
  `drafts/ColemanTrueAnnihilator.lean` slot (or serialized local
  check) with its own EXIT:0 at sha `bea56a38…5cf`; do not fold its
  verdict into the fused slot's EXIT.
- Log header (local route, exec §4): file, sha256, Lean 4.34.1, UTC,
  `free -h`, pre-registered mutation list verbatim, EXIT, elapsed.
- Kill criteria: EXIT≠0 = fix-or-STOP at this shape; no silent retry
  of an identical shape; no prec/guard raise as a workaround.

## 3. Step D1 — axiom gate (scratch only, after Check B EXIT:0)

- Scratch copy = emitted file + appended `#print axioms` lines
  (fully-qualified names; never in the emitted file itself), static
  preflight: print count = name count, diff = added lines only.
  Targets: both package terms, both consumption corollaries
  (`package_at_most_e_zeros`, `package_true_jet` instances), the
  fused-field/assembly corollary if emitted, plus every finite
  theorem (exec §4.1: every emitted theorem/lemma).
- Acceptance: EXIT:0; finite lemmas axiom-free or propext-only,
  stated per theorem; propext inherited if `cond2_t8` consumed —
  state it. STOP on `sorryAx`, `ofReduceBool`, unexpected
  `Classical.choice`/`Quot.sound`, any axiom beyond the pre-stated
  set, or a labelled field appearing in an axiom list (hypothesis in
  wrong shape — the fused field is a hypothesis, not an axiom).

## 4. Step D2 — binding mutations (scratch copies, original sha unchanged)

Per-mutation results quoted, never bare "mutations EXIT:1". Each
mutation on its own scratch copy; expected MUT_EXIT:1 (Lean rejects):

Finite six (exec §4.2): (1) 19980→19981 (dot shifts by pivot 44465);
(2) 19980→49707; (3) 19980→11880 (weighted-shadow regressions);
(4) `d0LogRow8[13]` 44465→44466 (pivot-unit fails);
(5) alpha[0] 1→3 in both `alphaFull8`/`alphaHol8` (α₀-unit fails);
(6) length-7 hol dot stated ≡0 mod 59049 (dot = 40554, truncation
control).
Package four (swarm96 §6.6 / swarm108 gate 6): (7) gateE 1→2 must
fail `checked` emptiness or gate_val; (8) vKnownDim:=13 must fail
`hvKnown` (also catches kernel_dim=13 confusion); (9) deltaR:=0 must
fail `hdeltaR`; (10) disk lead-sign swap (+1↔−1) must fail the
per-disk Shape/KnownPointC0 identification.
Any MUT_EXIT:0 = logged shape defect: reprice before quoting, never
silently drop the mutation. Original emitted sha re-verified
unchanged after the run.

## 5. Step E — ceiling move + docs (same turn as D passes, not before)

Only after B–D all pass: quotable whole as "t8 slice promotion
banked, modulo labelled theory fields [named]" — slice y≡0 mod 12,
Stage-1 shadow c=19980 mod 3¹⁰, theory fields labelled, not
true-Ann discharged beyond them; still not "t8 closed" (C3/assembly
corollary, curve_A wiring, S1a/S1c bridge identification remain
separate consumers). `delta_paid` moves only for delta actually
discharged by the banked `DeltaClassLe` proof, quoted with its
label. STATUS/plan/README/OBLIGATIONS/agents.md superseded in place
same turn. Replication to t6/t10/etc. waits on this template landing.

## 6. Caps (frozen; any raise = Jason/main decision, named as such)

- prec=10 / guard=15 frozen; no Coleman re-export in this lane
  (exec §6's 900s CAS cap applies only if main separately re-runs
  one — not authorised here; expiry = record + reprice, never silent
  extension, no silent extension on EXIT:4/124).
- No numeric Lean-slot cap is pre-registered in the Coleman sheets
  (swarm112 step C prices "1 serialized main / 1 GHA heavy slot"
  without seconds). Main pins `inner_timeout_seconds`/
  `timeout_minutes` at dispatch and records them; the 600/30 shape
  used for phi-assembly/enlarged-axioms slots is a precedent to
  adopt explicitly, not a frozen Coleman cap to quote. Timeout
  headroom is not a cap extension.
- Envelope: B (1 light) → C (1 serialized main or GHA slot, +1
  interface slot) → D (1 light, axioms+mutations) → E (docs, same
  turn). Nothing committed/pushed/submitted beyond Jason's standing
  H2 approval scope; R3/cap raises need Jason.

## Friction footer

- Trouble: three spec layers describe the fused artefact at three
  strengths — exec §3.3 (one fused field + assembly corollary),
  swarm96/108/112 (two package terms + 15 Prop parameters) — and the
  generator implements neither, so "implement emit_fused" can be
  staffed as either shape and both readings cite a sheet. Rule:
  emission slot brief names both deliverables explicitly (fused
  field `annihilator_vanishes_of_stoll_t8`/`p0_gate_t8` AND the two
  package terms) or main records which layer is deferred; measure =
  emitted theorem/term list in the step-B RESULT, not the brief.
- Trouble: the generator's own `FORBIDDEN` prose scan and its
  mode-blind `main()`/`--check` are invisible until implementation,
  and each invites a silent weakening (drop scan entries; check the
  finite layer and quote it as fused). Rule: step-B acceptance
  includes the scan-scope decision recorded in the emitted header
  and a `--check` run in fused mode; measure = header line + check
  command quoted in the RESULT.
- Guessed: nothing numeric; 600/30 flagged as precedent, not cap.
  Measured/read this slot: label block still 11×`None`, generator
  refusal/main/FORBIDDEN source, label-text forbidden-substring
  counts, interface structure/theorem names, file existence/shas,
  heavy-slot workflow inputs. Not verified: Check A log contents,
  m-pin/swarm99 RESULTs beyond their headers, mathematical
  correctness of any label text (main's adoption review is the gate).
