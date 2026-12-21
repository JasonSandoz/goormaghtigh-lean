# swarm97 — C13 dim-2 discharge checklist (artefacts × acceptance steps)

- Date: 2026-12-21. Light EXECUTE only: no git/Lean/heavy/GHA/downloads,
  no CAS, no content read beyond the two sources below.
- Sources, exclusively: `drafts/swarm96_c13_nonmd_inventory.md`
  (35 non-md `c13|dim2` filename matches, 502,504 B, all in `drafts/`;
  2 json, 5 gp, 1 py, 27 log; **0 `.lean`, 0 `dim2`-named**) and
  `drafts/swarm95_c13_final_acceptance.md` (§§0–7, dim-2 = §3).
- Status vocabulary: **candidate** = filename plausibly maps to a step,
  content/sha/terminal lines *unverified* (swarm96 read no content);
  **absent** = no filename in the inventory maps to it;
  **ancillary** = real C13 artefact, not a final-acceptance input.
  A candidate never discharges a step by existing.
- Current ceiling (swarm95 §7, unchanged by this checklist):
  `ker M ⊆ Sel_L`, `dim Sel_L ∈ {2,3}` given GRH + B2a, labels
  `[269]`, GRH, `delta_paid=0`, `poitou_owed=1`, `grh=1` stand.
  H2 OPEN. Nothing below is a discharge until the §3 lines print fresh.

## 1. Discharge checklist, in execution order (swarm95 §§0–3, 6)

### §0 Entry gate — before any CAS; any miss = `STOP reason=input_pin`, `EXIT:1`

- [ ] Named frozen cap on record:
  `DECISION c13_final_acceptance cap=<N>s cap_name=<name> cap_source=<where named>`
  — **absent**: no final-acceptance log/script in inventory to carry it;
  this slot sets/raises no cap; timeout at named cap = `EXIT:124`, no retry.
- [ ] Sign-offs on record:
  `DECISION c13_final_acceptance signoff_dispatch_brief=<name/date> signoff_relaxed_design=<name/date>`
  — **absent** from non-md inventory (the brief/design are `.md`, outside
  swarm96's scope; sign-off itself still unrecorded in any inventoried file).
- [ ] Export + exporter pinned by *full* sha256 (prefix-only = unfilled;
  expected prefixes `b7140d91…` / `2219851f…`), sha re-verified at log open:
  `DECISION c13_final_acceptance pins export_sha256=<full> exporter_sha256=<full>`
  — candidates: `drafts/c13_selmer_export.json` (80,645 B, export);
  exporter ambiguous between `drafts/c13_selmer_export.gp` (29,157 B) and
  `drafts/c13_selmer_fast_json.gp` (56,449 B) — **gap: which file the
  `2219851f…` pin names is not decidable from filenames**; neither sha
  verified here. `drafts/stoll_q_c13_export.json` (159,174 B) is by name
  the Stoll/cond2 export, *not* presumed to be this pin — do not substitute.
- [ ] C0 + gamma artefacts pinned by full sha256:
  `DECISION c13_final_acceptance c0_artefact_sha256=<full> gamma_artefact_sha256=<full>`
  — **absent**: no `c0`-, `gamma`-, `269_primes`- or `269_gamma`-named
  non-md file in inventory. Nearest name, `drafts/branchB_c13_269_audit.py`
  (3,116 B), is an audit candidate only; it is not by name either artefact.
- [ ] Verbatim C0 terminal line consumed (not paraphrased/stale):
  `RESULT c13_269_primes c=<c> types=<[(e1,f1),...]> twin_idx=<t> twin_f=2 beta0_val_twin=1 beta0_val_other=0 factorpadic_degrees_match=1 ok=1`
  — **absent** as an inventoried artefact; `P_twin` consumed only by
  `twin_idx` + C0 sha.
- [ ] Verbatim gamma terminal line consumed:
  `RESULT c13_269_gamma route=light clgp=[1,[],[]] dlog=vacuous s=1 b=1 gamma_parity=e_twin norm=<square|adjusted|unnormalized> c2_ok=1`
  — **absent** as above; `γ` consumed only by coefficients/denominators +
  sha in that artefact. Re-deriving `γ`, re-running extraction, or
  substituting `β₀ = 14 − θ` for `γ` voids the slot. Consumed C2 content:
  `(γ) = P_twin`, `|Nγ| = 269²`, `φ(γ) = e_twin`, `γ ∉ U_S`, `β₀`
  negative control rejected.
- [ ] Forbidden throughout, attested in log: no Dedekind at 269
  (`index = 1101824 = 2^12·269`; `[(1,2),(23,1)]` never the type), no
  power-basis reduction mod 269 anywhere, no `θ`/`z = 1/θ` drift
  (`g = x^25 + 4*sum(i=0,24,x^i)`), no `bnfsunit`/`bnfcertify`
  (historical candidate `drafts/pari_20261219_c13_bnfcertify.log`, 92 B —
  its `EXIT:124 @3600s` stands; it must not be re-run or converted).

### §1 Reproduced-`M` control — before any `γ` row value

- [ ] Same code path that will evaluate `γ` rows first reproduces `M`
  entry-identically from `a₀…a₄₄`: ambient `U_S` dim 45, `M` 45×45,
  rank 43, `ker M = ⟨α₀, α₁⟩`, `α₀ = a₀a₂`, `α₁ = a₆a₁₀a₁₁`, ker supports
  `{0,2}`, `{6,10,11}`. Mismatch = `STOP reason=repro_mismatch`, `EXIT:1`,
  no `γ` values computed/quoted.
  Candidates (machinery/history only, none is this control):
  `drafts/c13_selmer_fast.gp` (42,672 B), `drafts/c13_selmer_fast_json.gp`,
  `drafts/c13_selmer_verify_20261220.log` (1,237 B),
  `drafts/pari_20261219_c13_selmer_fast{1,2,3,4}.log`
  (2,490 / 4,791 / 15,894 / 16,478 B). **Gap: no reproduced-`M` /
  final-acceptance script or log exists by name; the fast1–4 logs are
  stale-basis risk if quoted as this control.**
- [ ] Row functionals exactly as in `M`, nothing added/dropped: norm rows
  `v_ℓ(N·) mod 2`, `ℓ ∈ S_fin = [2, 3, 538073, 1167482317, 3456875449,
  140841385373621]`, plus sign row; local rows at `v ∈ S_fin`, Cassels
  pairing vs exported beta spans, dims `12/8/5/5/3/5 = dim Im_v` (B2a).
  Source candidate: the pinned `c13_selmer_export.json` above.

### §2 `star_extra` computation — the one remaining bit

- [ ] `(★)` row `★(x) = ⟨x, β₀⟩_269 = ∏_{P|269} nfhilbert(nf, x, β₀, P)`,
  `β₀ = 14 − θ` as functional only, never a column. Evaluate `★` on all
  45 `a_j` (Hilbert product; tame `Legendre(Norm_{F_269²/F_269}(x mod
  P_twin))` cross-check for units only). Required: `★(α₀) = ★(α₁) = 0`
  exactly and `★` nonzero somewhere on the ambient norm kernel
  (nonvacuity witness recorded).
  — **absent**: no `star`/`relaxed`/`final_acceptance`-named script or log.
  `drafts/c13_sgen_valuations.gp` (17,356 B) + its 6 logs (below) are
  S-generator valuation ancillaries by name, not the `(★)` evaluation.
- [ ] Row functionals + `★(γ)` on pinned `γ`; `v_{P_twin}(γ) = 1`, so
  Hilbert product only — tame shortcut on `γ` voids the slot. Record
  `m_γ` (45-vector), `★(γ)`, consumed `norm=` verbatim; `square|adjusted|
  unnormalized` all eligible, unnormalized `γ` never discarded for norm.
  — **absent**, same gap as above (depends on the missing gamma artefact).
- [ ] Form `M_rel = [M | m_γ]` 45×46 and `M_true` = `M_rel` + `(★)` row
  46×46, exported order, `γ` last; exact `F₂` algebra; ranks and explicit
  46-coordinate kernel bases recorded. Pre-registered, all required:
  `rank_rel = 43`, `ker_rel = 3`, basis `α₀, α₁, ξ = γ·a` with `a`'s
  support and `ξ` explicit as element; `★` vanishing on `ker M`.
- [ ] `star_extra := ★(ξ) ∈ {0,1}`; invariance recorded, not assumed:
  unchanged under `ξ ↦ ξ·α₀` and under `γ ↦ γ·α₀`; `ker_true` computed
  from the explicit `M_true` kernel (dim-2 requires `ker_true = 2`),
  never by subtraction `3 − star_extra` alone.
- [ ] Negative controls all fail correctly, on record, before any decisive
  line: norm-adjusted `α₀·a_j` (`⟨a_j, β₀⟩ = −1`) rejected by `M_true`;
  `β₀`-as-column rejected by consumed C2 (acceptance there = STOP, void);
  wrong-prime template (omitting ramified `538073`) fails at
  kernel-pass/row stage, failing line recorded; ambient element in place
  of `γ` rejected by C2 parity; `β₀` vs `−β₀`, `θ` vs `z = 1/θ` give same
  `★` on units and same `star_extra`; Hilbert product over
  `S_fin ∪ {269, ∞}` = 1 on ambient norm-kernel and `(ξ, β₀)`-type pairs.
  Any control wrong-way = `STOP reason=control_fail`, `EXIT:1`, void.
  — **absent**: no control/mutation artefact for this slot by name
  (`branchB_c13_269_audit.py` is the only 269-named code; content unknown).

### §3 Dim-2 terminal set — only `star_extra = 1`, fresh, verbatim, in order

- [ ] Exactly once each, no stale carry-over, no §5 deviation present:
  ```
  RESULT c13_269_relaxed gamma_parity=e_twin norm=<square|adjusted|unnormalized> ok=1
  RESULT c13_269_relaxed rank_rel=43 ker_rel=3 star_extra=1 ker_true=2 ok=1
  RESULT c13_269_redundancy PASS
  RESULT sfin_reconfirm C13 PASS-WITH-269-REDUNDANCY
  EXIT:0
  ```
  — **absent**: no inventoried log is named for this run; no line above
  may be quoted as printed until a fresh final-acceptance log exists.
- [ ] Meaning claimed at exactly §3 ceiling: `dim Sel_L = 2`,
  `Sel_L = ker M`, representatives `α₀, α₁`, modulo GRH + B2a; `[269]`
  discharged via Option A (export byte-identical,
  `omittedModelBadPrimes == [269]` stays; discharge record in the
  instantiation brief cites C0 + gamma/C2 + this slot's artefacts;
  metadata-only A2 re-export only with field-by-field diff).
  — **gaps**: (i) no A2/re-export artefact by name (and none may be
  created without the diff); (ii) instantiation brief / discharge record
  is `.md`-side, outside swarm96 — its existence/state is *not* evidenced
  by the inventory; (iii) **0 `.lean` files**: no C13/dim2-named Lean
  artefact exists to carry the discharge into Lean (see §3 below).
- [ ] Surviving labels kept undiminished in every claim line: GRH
  (incl. `clgp=[1,[],[]]` GRH-conditional), B2a, `delta_paid=0`,
  `poitou_owed=1`, `grh=1`. Forbidden even after PASS: "class group
  trivial unconditionally", "`dim Sel_L = 2` unconditionally", dropping
  any label, H2 progress beyond the C13 `[269]` discharge.
- [ ] σ/cond2/Slot V stand unchanged, no reopening/re-derivation owed.
  Standing candidates by name: `drafts/stoll_q_c13_export.json`,
  `drafts/stoll_q_c13_20261219.log` (614 B),
  `drafts/stoll_q_c13_20261219_n170.log` (470 B),
  `drafts/stoll_q_c13_verify_20261220.log` (513 B),
  `drafts/stoll_q_verifier_selftest_c13_20261220.log` (3,362 B),
  `drafts/check_20261220_cond2_bridge_c13gate.log` (467 B),
  `drafts/check_20261220_cond2_c13gate_axioms.log` (5,153 B).
  Note: `drafts/c13_slot_gs.gp` (47,452 B) is Slot GS by name — *not*
  Slot V; do not cite it as Slot V standing evidence.

### §6 Artefact + void conditions (apply to the whole run)

- [ ] Single artefact, sha256 printed in log, containing: §0 decision
  lines + consumed C0/gamma terminal lines verbatim, pinned shas, named
  cap; reproduced-`M` outcome; `★` on all `a_j` + tame cross-checks +
  `★(α₀)`, `★(α₁)`, nonvacuity witness; `m_γ`, `★(γ)`, `norm=`;
  `M_rel`/`M_true` ranks + explicit kernel bases, `ξ`, `a`, invariance
  checks; all control outcomes with failing lines; terminal set + `EXIT`.
  — **absent**: this artefact does not exist in the inventory; creating
  it is the slot's output, and its sha is what the discharge record cites.
- [ ] Void (`EXIT:1`, hold stands) if any of: §0 gate unfilled/mismatched
  at CAS start; `γ` re-derived/substituted or `β₀` as column;
  `bnfsunit`/`bnfcertify`/Dedekind-at-269/power-basis-mod-269 step;
  `★(γ)` by tame shortcut; PASS without reproduced-`M` + controls;
  dim-2 and dim-3 sets both printed, or either with a §5 deviation;
  stale line carried over; any label dropped in claim lines.
- [ ] Non-dim-2 outcomes pre-committed, not reinterpreted: `star_extra=0`
  prints the §4 set (`ker_true=3`, `STOP dimSel=3 exported_kerDim=2`,
  `EXIT:1`, explicit `ξ`) and owes the §4 reopen list (exported row
  kerDim 2→3; σ/cond2; Slot V; Poitou; `[269]` record; H2 assembly
  consumers) — main/Jason's call, nothing repaired in-slot. Any §5
  deviation (`rank_rel=44`, `ker_rel≠3`, `★` vacuous, `★(αᵢ)≠0`,
  repro/invariance/control failure, missing/duplicated line, traceback)
  prints one named `STOP reason=<…>` + `EXIT:1` (timeout `EXIT:124`);
  ceiling stays `dim Sel_L ∈ {2,3}`, no PASS-by-reinterpretation,
  Option B/D fall-through never decided in-slot.

## 2. Every inventoried artefact, mapped (35/35)

| Artefact(s) | Maps to | Status |
|---|---|---|
| `c13_selmer_export.json` 80,645 B | §0 export pin, §1 `M`/beta spans | candidate; sha unverified |
| `c13_selmer_export.gp` 29,157 B; `c13_selmer_fast_json.gp` 56,449 B | §0 exporter pin (one of them) | candidate; **which one = gap** |
| `c13_selmer_fast.gp` 42,672 B | §1 machinery | candidate; not the §1 control |
| `branchB_c13_269_audit.py` 3,116 B | §0/§2 269 audit | candidate; not C0/gamma/control by name |
| `c13_selmer_verify_20261220.log` 1,237 B; `pari_20261219_c13_selmer_fast{1..4}.log` | §1 history | candidate history; stale if quoted as control |
| `stoll_q_c13_export.json` 159,174 B; `stoll_q_c13_20261219{,_n170}.log`; `stoll_q_c13_verify_20261220.log`; `stoll_q_verifier_selftest_c13_20261220.log`; `check_20261220_cond2_bridge_c13gate.log`; `check_20261220_cond2_c13gate_axioms.log` | §3 σ/cond2 stand (post-PASS) | candidate standing evidence; not slot inputs |
| `pari_20261219_c13_bnfcertify.log` 92 B | §0 forbidden-rerun record | ancillary; `EXIT:124 @3600s` stands |
| `c13_sgen_valuations.gp` 17,356 B; `pari_20261220_c13_sgen_valuations{,_pathfail,_retry1,_retry2,_retry3,_retry4}.log` (659/188/743/706/638/5,364 B) | — | ancillary; pathfail/retry chain = stale-quote risk |
| `c13_slot_gs.gp` 47,452 B; `pari_20261220_c13_gs_shaving{,_retry1}.log` (845/1,101 B) | — (Slot GS ≠ Slot V, §3) | ancillary |
| `delta_unit_legendre_c13_20261220.log` 2,700 B | §3 label `delta_paid=0` context | ancillary; pays no delta |
| `halving_c13_toy_fast.log` 438 B; `halving_c13_validation_2248.log` 254 B; `pari_20261219_halving_gp_calib_c13.log` 330 B; `pari_20261219_halving_gp_fast_calib_c13.log` 504 B | §4 item 6 consumer (only if dim-3) | ancillary downstream |
| `pari_20261219_c13_bnfinit.log` 348 B; `pari_20261219_c13_quotient.log` 104 B | — | ancillary field/quotient history |

Count check: 2 json + 5 gp + 1 py + 27 log = 35, matching swarm96.
No inventoried file maps to: C0 artefact, gamma artefact, final-acceptance
script, final-acceptance log/artefact, reproduced-`M` control record,
`(★)`/`m_γ`/`M_rel`/`M_true` record, negative-control record, A2 re-export.

## 3. Gaps, ranked by what blocks discharge

1. **No C0 artefact, no gamma artefact** (no such filename; hence no
   `c0_artefact_sha256`/`gamma_artefact_sha256`, no verbatim
   `c13_269_primes` / `c13_269_gamma … c2_ok=1` lines to consume).
   §0 gate cannot be filled; slot is `input_pin` STOP until both exist
   and are pinned. This is the critical path — everything else waits.
2. **No final-acceptance script/log/artefact at all** — §§1–2 have no
   executor and §3/§4/§5 lines have nowhere fresh to print; the §6
   artefact (with printed sha256) does not exist to be cited.
3. **Exporter identity ambiguous** (`c13_selmer_export.gp` vs
   `c13_selmer_fast_json.gp`) and no sha in the inventory verifies the
   `b7140d91…` / `2219851f…` prefixes; full-sha pins unfilled.
4. **0 `.lean` files, 0 `dim2`-named files/dirs** (swarm96 filename check
   over all `.lean`): even a clean §3 PASS discharges `[269]` only as a
   CAS/artefact record (Option A + instantiation-brief citation); there
   is no C13-named Lean file to receive it. Caveat, verbatim from
   swarm96: C13 Lean content may live inside generically named files —
   filename absence proves no *named* artefact, not no content; a
   content grep (out of this light scope) is required before claiming
   "no Lean C13 content", and generic-name branchB/LTS non-md artefacts
   were likewise not captured.
5. **No named cap / sign-off record** in any inventoried file; unnamed
   cap = `input_pin` STOP. Caps frozen; naming one is main/Jason's.
6. **Stale-quote surface**: 27 logs include retry/pathfail chains
   (sgen ×6, gs_shaving ×2) and selmer_fast1–4; none may be quoted as
   §1/§2 evidence. Only fresh lines from the §6 artefact count.
7. Post-PASS bookkeeping unevidenced in inventory: instantiation-brief
   discharge record, `omittedModelBadPrimes == [269]` confirmation,
   label-preserving claim lines — all `.md`/generic-name side, to be
   verified there, not assumed from this inventory.

Net: dim-2 discharge is **spec-complete, artefact-blocked at §0**
(gaps 1–3, 5), with the Lean-side landing spot unnamed/absent (gap 4).
Next critical-path step, in order: land + pin C0 and gamma artefacts,
resolve exporter identity + full shas, name cap/sign-offs, then run the
single final-acceptance slot exactly as §1–§2 above. No step here
authorizes a cap raise, a `bnfcertify` retry, or any label drop.

## Friction footer

- Friction: the inventory's completeness (35 files, byte-exact) invites
  reading candidate filenames as satisfied steps — e.g. treating
  `c13_selmer_verify_20261220.log` as the §1 reproduced-`M` control or
  `c13_slot_gs.gp` as Slot V — when swarm96 read no content and the
  three artefacts the slot actually consumes (C0, gamma, final log)
  are precisely the ones with no filename at all.
- Smallest fixing rule: in checklist work, mark every mapping
  candidate/absent/ancillary, count-map 100% of the inventory (35/35
  above) so unmapped files can't hide, and state the filename-only
  caveat wherever "0 Lean files" is quoted.
- Measure: a future discharge claim is trustworthy only if it cites the
  §6 artefact sha + fresh §3 lines; any claim citing a pre-existing
  inventoried log as acceptance evidence means this checklist was
  bypassed.
