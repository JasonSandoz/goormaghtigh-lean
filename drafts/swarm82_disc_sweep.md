# swarm82 3/10 — disc_pol/disc_field conflation sweep (sibling probes)

Date: 2026-12-21. Scope ONLY this file; sibling sheets listed with
file:line, NOT edited. NO Lean/git/heavy CAS/dispatch.
Per `drafts/swarm81_t3_kill.md` §4.1/§4.5: `disc_pol=disc(g)`,
`disc_field=d_K=nf.disc`, `disc_pol=index²·disc_field`; any bar
`nf.disc == disc(g)` with index>1 false-kills. Method: grep
`nf.disc|disc_ok|poldisc|disc_pol|disc_field`, `1430784`,
`assert(.*nf.disc`, and `(disc|d_K|fieldDisc) *(==|=)` over
`drafts/*.{md,gp,py}`, contexts read for every hit class below.
No CAS run: type classification is by stated source/index only.

## A. CONFLATED — live acceptance bars (fix before any re-dispatch)

All are the t3 chain (disc_pol=1430784=2^8·3^5·23 vs
disc_field=89424=2^4·3^5·23, index 4). Correct bar:
`disc_field_ok=(nf.disc==89424)`, optionally
`disc_pol_ok=(poldisc(g)==1430784)`, `index_ok=(disc_pol==16*disc_field)`.

| file:line | conflation |
|---|---|
| `drafts/smallt_t3_probe_ready.gp:33` | header: "disc=1430784 … (disc_ok=1)" for nf.disc print |
| `drafts/smallt_t3_probe_ready.gp:65` | `disc_ok=(nf.disc==1430784)` — the false-kill itself |
| `drafts/smallt_t3_probe_script.md:35,39` | prints `disc=",nf.disc` (untyped label) |
| `drafts/smallt_t3_probe_script.md:57` | acceptance "disc=1430784 exactly" |
| `drafts/smallt_t3_probe_script.md:69` | kill on "disc … mismatch" (inherits :57) |
| `drafts/smallt_t3_exact.md:36` | "Accept all: disc=2⁸·3⁵·23=1430784; zk={…,z³/2,z⁴/2}" — self-contradictory (index 1 ∧ halves) |
| `drafts/smallt_t3_exact.md:39` | kill on disc mismatch |
| `drafts/t3_next_exact.md:50,54` | prints `disc=",nf.disc` untyped |
| `drafts/t3_next_exact.md:61` | acceptance "disc=2^8*3^5*23=1430784" |
| `drafts/t3_next_exact.md:66` | kill on disc/basis mismatch |
| `drafts/finish_smallt.md:42` | acceptance "disc=2^8·3^5·23" (no value, same bar) |
| `drafts/finish_smallt.md:44` | kill on disc mismatch |
| `drafts/swarm77_smallt_t3_audit.md:25` | bar restated disc=1430784 |
| `drafts/swarm77_smallt_t3_audit.md:48` | endorses `disc_ok=(nf.disc==1430784)` as "✓ improvement" |
| `drafts/swarm77_smallt_t3_audit.md:109,112` | accept only if disc_ok=1 |
| `drafts/swarm77_smallt_t3_audit.md:121` | kill routing on disc mismatch |
| `drafts/swarm77_gate_queue.md:121` | gate: "disc=2^8·3^5·23=1430784" before G2 |
| `drafts/swarm78_t3_dispatch.md:89` | RESULT bar disc=1430784, disc_ok=1 |
| `drafts/swarm78_t3_dispatch.md:111` | kill on disc/basis mismatch |
| `drafts/swarm79_t3_ready.md:107` | readiness: disc_ok "(vs 1430784)" |
| `drafts/swarm79_queue.md:101` | queue bar disc=1430784/disc_ok=1 |

## B. AMBIGUOUS / AT-RISK — not yet a false bar, will become one if copied

- `drafts/t17_t18_probe_plan.md:26` formula is `|disc f_t|` (disc_pol,
  correctly typed); `:35-39` explicitly "disc(f_t) is not d_K" ✓.
  But `:50-55` §0 mixes types in one assert-target list: t17 gives
  `d_K=2^32*P25*P38, index 2^16`, t18 gives only
  `disc(g36)=-2^68*3^34*…; index unknown`; then `:62-65` "print disc,
  index … Assert … disc/index vs §0. Any mismatch = stop". For t18
  there is no disc_field target to assert nf.disc against — asserting
  vs disc(g36) false-kills (index unknown, expected >1). Fix at
  dispatch: t17 `disc_field_ok` vs 2^32·P25·P38 + index 2^16;
  t18 assert only `disc_pol_ok=(poldisc==disc(g36))` and
  `index_ok=(disc_pol==index²·disc_field)` with index reported.
  Same mixed pinning, correctly labelled but copy-risk:
  `drafts/branchA_t17_t18_export.md:38` (t17 d_K) vs `:55` (t18
  disc(g36)); `drafts/branchA_t18_pipeline.md:33,41` (disc(g36),
  v(d_K) formulas — typed ✓).
- `drafts/t3_small_curve_pipeline.md:33` "Field: … disc matches"
  (untyped; :29 is disc_pol=1430784, so "matches" invites the
  conflation). Its G1 kill at §2 is hK/basis only, so no false bar.
- `drafts/branchB_wall1.md:192-193` quotes Lean `discr 1430784`
  beside h_K/basis/units as "format precedent" — typed as discr ✓,
  but a copier lifting it as field data repeats t3. Contrast
  `:193-194` `d_{K8}=-2^6*23*282809` correctly field-typed.
- `drafts/c7_ker4_audit.md:18` "disc(f) = 17P" — odd part only,
  untyped shorthand (disc_field=2^12·17·P per
  `drafts/c7_selmer_export.gp:833`, index 64 at `:834`); not a bar,
  do not quote as disc_pol or disc_field.
- Bare `print("disc=",nf.disc,…)` label (value is disc_field,
  label untyped) in every exporter, e.g.
  `drafts/c7_selmer_export.gp:832`, `drafts/c13_selmer_export.gp:490`,
  `drafts/c19_selmer_export.gp:234`, `drafts/selmer_export_general.gp:313`,
  `drafts/t{4,5,6,8,9,10,11,12,14,15,16,17,18}_selmer_fast*.gp:879-934`
  (line varies by version), `drafts/wall1_c{7,13,19}_selmer_pipeline.md:281/311/239`.
  Harmless inside scripts that also print index; rename to
  `disc_field=` in any new script (JSON already uses `fieldDisc`,
  e.g. `drafts/selmer_export_general.gp:594` ✓; older
  `drafts/make_exporter.py:563` / `drafts/t4_selmer_fast.gp:1172`
  JSON key `"disc"` for nf.disc — untyped, superseded by fieldDisc).

## C. CORRECT — do NOT "fix" (disc_pol or disc_field properly typed)

- Lean-side disc_pol=1430784: `drafts/obligations_rows.md:89`
  (discr_g, Sylvester route), `drafts/zone3_audit.md:57,148`
  (discr_g / disc(g) table), `drafts/t3_small_curve_pipeline.md:29`.
- Already-corrected t3 sheets (disc_field=89424, index 4):
  `drafts/next_t3_disc_adjudication.md:18,20,25,34-36,47`,
  `drafts/build_t3_g2_card.md:13,15,17`,
  `drafts/impl_t3_g2_exporter.md:16-23`,
  `drafts/apply_t3_exporter_gen.md:17-19,42,46`,
  `drafts/gate_t3_gen_exec.md:24-25`; historical quoting of the old
  bar with disc_ok=0 context: `drafts/swarm80_gha_new_runs.md:85,90-91,155-156`,
  `drafts/swarm81_queue_v2.md:78-79,89-91`,
  `drafts/swarm81_r4b_next.md:21-22,90,95`,
  `drafts/next_gha_queue2.md:21`, `drafts/build_status_fold_0855.md:71`.
- Branch A field-data/pipeline sheets separate disc(g)/d_K/index
  throughout, e.g. `drafts/branchA_t6_field_data.md:60,88`,
  `drafts/branchA_t8_t9_field_data.md:73,75,100,105`,
  `drafts/branchA_t10_t11_field_data.md:38,41`,
  `drafts/branchA_t14_t15_field_data.md:113,137`,
  `drafts/branchA_t20_t21_field_data.md:69`
  (`disc(g)=index^2*dK`); modelBad from `factor(abs(poldisc(g)))`
  vs S from `factor(nf.disc)` kept distinct:
  `drafts/selmer_export_general.gp:336,340`,
  `drafts/make_exporter.py:482,489`.
- `drafts/t20_nfdisc_listp.md:30-35,219-225,277,307`: partial-order
  disc vs d_K vs discg distinguished, ratio/index asserted — model
  for the t18 fix in §B.
- `drafts/delta_unit_bound_plan.md:104`,
  `drafts/delta_unit_results.md:29,148,154,225`: assert
  `disc(g)/fieldDisc=index²` — the correct invariant form.

## D. Exporter nf.disc asserts — field-typed, no conflation found

Each asserts nf.disc against a fieldDisc value with index asserted
alongside (index>1, so constant cannot be disc_pol):
`drafts/c7_selmer_export.gp:833-834` (2^12·17·P, index 64),
`drafts/c13_selmer_export.gp:491-492` (…9601024, index 1101824),
`drafts/t5_selmer_fast.gp:36,941-942` (|nf.disc|=2^8·P, index 16),
`drafts/c7_sgen_valuations.gp:72`, `drafts/c13_sgen_valuations.gp:52`,
`drafts/c19_sgen_valuations.gp:87`, `drafts/t10_sgen_valuations.gp:70`,
`drafts/t15_sgen_valuations.gp:75`, `drafts/t16_sgen_valuations.gp:62`,
`drafts/c13_slot_gs.gp:583` (all "fieldDisc mismatch" wording);
design sheets `drafts/c7_slot_v_design.md:89,147`,
`drafts/c19_slot_v_design.md:95,191`, `drafts/t10_slot_v_design.md:138`,
`drafts/t15_slot_v_design.md:179`, `drafts/t16_slot_v_design.md:189`.
No sibling probe/exporter outside t3 has a `nf.disc == disc(g)` bar.

FOLD: conflation is confined to the t3 chain — 20 live bar/kill
lines in 10 sheets (smallt_t3_probe_ready.gp:33,65;
smallt_t3_probe_script.md:57,69; smallt_t3_exact.md:36,39;
t3_next_exact.md:61,66; finish_smallt.md:42,44;
swarm77_smallt_t3_audit.md:25,48,109,112,121;
swarm77_gate_queue.md:121; swarm78_t3_dispatch.md:89,111;
swarm79_t3_ready.md:107; swarm79_queue.md:101) all demanding
nf.disc=disc_pol=1430784 instead of disc_field=89424 (index 4);
no other curve's probe/exporter bar conflates (all nf.disc asserts
are fieldDisc+index, Branch A sheets type disc(g)/d_K separately),
but t17_t18_probe_plan.md:50-65 is the next false-kill risk (t18
§0 gives only disc_pol, index unknown, yet probe asserts disc vs
§0) — fix t3 bars to disc_field_ok/disc_pol_ok/index_ok and type
t18's bar before dispatch; sheets in §C must not be "fixed".

## Friction footer

- Trouble: grep for `disc` drowns in discr/discrepancy/discuss and
  100+ exporter print lines; the conflated bars hide as bare
  `disc=1430784` with no `nf.disc` on the same line (only
  smallt_t3_probe_ready.gp:65 and swarm77 audit:48 name the type).
  Rule: sweep by constant value (1430784) + acceptance verbs
  (accept/kill/disc_ok) in addition to typed names; classify by
  context, not line. Measure: this sweep found finish_smallt.md:42
  and swarm77_gate_queue.md:121, which swarm81 §4.1's minimum list
  missed.
- Trouble: "sibling probe sheets" is undefined — probe, queue,
  dispatch, readiness, audit and exporter sheets all carry copies
  of bars. Rule: briefs name the sheet classes; sweeps state the
  classes covered (here: all drafts/*.md,gp,py). Measure: zero
  bar copies found outside the classes swept on re-grep.
- Guessed: nothing computational; §D constants taken as fieldDisc
  because index>1 is asserted beside them and sgen/slot sheets
  label them fieldDisc — values not recomputed (no CAS in scope).
