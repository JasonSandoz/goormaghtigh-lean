# swarm95 — C13 light-route input pins (spec §0 artefact pins)

Scope ONLY this file. Light only: read-only ls/grep/sha256;
no Lean/git/heavy/GHA/downloads, no CAS run. Supplies the
three artefact pins `drafts/swarm95_c13_gamma_light_spec.md`
§0 left owed at dispatch: (a) C13 export, (b) cached bnf
artefact or exact recomputation command, (c) C0 output.
Result: (a) PINNED below; (b) NO cached artefact exists —
exact recomputation command pinned below; (c) MISSING —
no C0 artefact on disk, main must pin its production at
dispatch (list §3). Labels verbatim: `[269]`, GRH,
`delta_paid=0`, `poitou_owed=1`, `grh=1`. H2 OPEN.

## 0. Spec draft-input pins re-verified

All six sha256 in light spec §0 recomputed this run and
match verbatim (pricing `d2555f7a…`, design `ddb418c4…`,
269 spec `1a78f7be…`, G1 decision `9ac305e6…`, probe
`8dc78da6…`, prime269 audit `26c0aee5…`). Light spec
itself: `58879ad248b142e5ab44aea7c5824d6d0f5871e864a1c73a4b0d7731149c1432  drafts/swarm95_c13_gamma_light_spec.md`.

## 1. (a) C13 export consumed — PINNED

```
b7140d9146aeb5c4212e2a4f5d2faf2af98e95d38ef09ae69006192fafd5967e  drafts/c13_selmer_export.json
2219851f18eef6dab0cdd1343d42cd638e25cb366028b89efbec27577e68d807  drafts/c13_selmer_fast_json.gp
```

Export: 80645 bytes, mtime 2026-12-20 06:24; provenance
inside it names script `drafts/c13_selmer_fast_json.gp`,
date `2026-12-20T06:24:59+00:00`, GP/PARI 2.17.4, and
embeds exporter sha256 `2219851f…` — identical to the
exporter file's current sha256 above, so the stale-basis
control (probe §3.4) passes on current disk state:
export and exporter are mutually consistent, neither
drifted since export. `omittedModelBadPrimes:[269]`
present in export as spec assumes. Any dispatch whose
slot log shows a different export sha = STOP
`reason=input_pin` per light spec §0/§5.

## 2. (b) bnf artefact — NO CACHE; recomputation pinned

No serialized bnf cache exists in the repo: no
`*.bin`/`*.dat`/cache artefact (maxdepth-3 find, excl.
`.git`/`.lake`), and no `writebin` in any C13 script
(`c13_selmer_fast_json.gp`, `c13_selmer_export.gp`,
`c13_selmer_fast.gp`). The exporter recomputes bnf
in-process every run. Exact recomputation (exporter
lines 898–918, verbatim conventions θ-basis):

```
g = x^25 + 4*sum(i=0,24,x^i);
nf = nfinit(g);
bnf = bnfinit(g);
```

Recorded cost on disk (`drafts/pari_20261219_c13_bnfinit.log`,
sha256 `64f8427909d3d12a6463e3066374382e1be6bbeb47574a4c0be993704cead409`):
`nfinit_ms=69`, `bnfinit_ms=1057`, `index=1101824`,
`sign=[1, 12]`, `clgp=[1, [], []]`, `fu_count=12` —
but that run also printed a stack-size warning
(4000000000 bytes ≈ 3814.697 Mbytes), so main must pin
the stack/memory envelope in the dispatch brief (light
spec §1.2: unnamed cap = dispatch incomplete); this file
sets no number. GRH label as in export flags:
class/units GRH-CONDITIONAL via `bnfinit`, bnfcertify
EXIT:124 @3600s stands, no rerun.

Two consequences main should note at dispatch (flagged,
not decided here):
- `clgp=[1,[],[]]` (also asserted in exporter:
  `assert(bnf.clgp[1] == 1, "class group not trivial")`)
  means the light spec §2–§3 discrete-log system has no
  cyclic factors: every `v(·)` is the empty vector and
  the square-root solve is vacuous, IF the recomputed
  bnf reproduces trivial class group. Extraction then
  reduces to `bnfisprincipal` on `P_twin` itself
  (`𝔰=𝔟=1` admissible). Spec machinery still applies;
  nothing here pre-accepts that outcome.
- Light spec §2.2 convention pin asks for a probe on
  "one class-group generator ideal from the bnf
  presentation" — none exists if `clgp` is trivial.
  Main's brief should state the substitute convention
  pin (e.g. `(β₀)` probe + zero-vector check on
  `bnfisprincipal(P_twin)`), else the slot must STOP
  `reason=c2_reject` on a literal reading.

## 3. (c) C0 output — MISSING, main must pin at dispatch

No C0 artefact exists on disk: grep for
`idealprimedec…269`, `P_twin`, C0 `ok=1` over
`drafts/*.log|*.json|*.txt|*.out` returns nothing;
`drafts/prime269_audit.md` asserts `e_P=1` ∀P|269 in
prose but contains no `idealprimedec(nf,269)` machine
output. C0 has not been run (or not saved). Exact
missing-artefact list main must pin in the dispatch
brief — either as a pre-produced artefact (path+sha256
recorded before the solve) or as the first in-slot CAS
step under the named light cap, with output saved and
sha256 printed in the slot log:

1. `idealprimedec(nf, 269)` full list: each prime's
   `(e_P, f_P)`, `c = #{P|269}`, `Σ e_P f_P = 25`,
   all `e_P = 1` machine-checked.
2. `P_twin` identified as the unique `f = 2` prime,
   with `θ ≡ 14 mod P_twin` checked in the maximal
   order (no Dedekind, no power-basis reduction mod 269).
3. β₀ = 14 − θ valuations machine-checked:
   `v_{P_twin}(β₀) = 1`, `v_P(β₀) = 0` at other P|269.
4. `factorpadic` cross-check and terminal `ok=1`
   (light spec §0(c) shape verbatim).

Absent that pin, dispatch is incomplete and the slot
stops `reason=input_pin` before CAS (light spec §5).

## 4. Dispatch checklist for main (one line each)

- Export sha `b7140d91…` + exporter sha `2219851f…`
  (§1) quoted in brief; slot log re-hashes before CAS.
- bnf: recomputation command §2 quoted verbatim;
  named light cap (wall-clock + memory/stack envelope)
  in brief; no cache to pin.
- C0: production route chosen per §3 (pre-produced
  path+sha, or in-slot first step + saved artefact).
- §2.2 convention-pin substitute for trivial `clgp`
  stated in brief (§2 above).
- Recorded `DECISION c13_gamma route=light-only` +
  G1/design sign-offs (light spec §1.1) — not on disk
  as of this run; still owed, not supplied here.

Friction footer:
- Trouble: (i) "cached bnf" language in pricing/spec
  implies an artefact that does not exist — every prior
  run recomputed `bnfinit` in-process and saved only
  logs, so a dispatch brief saying "use the cache"
  would send the slot hunting or silently recomputing
  unpinned; (ii) C0 is discussed as an input in three
  drafts but was never run/saved, so it is easy to
  dispatch assuming it exists; (iii) trivial `clgp`
  makes two spec steps (dlog solve, generator-ideal
  convention probe) degenerate/impossible as literally
  written, inviting improvisation inside the slot.
- Smallest fixing rule: dispatch briefs pin inputs by
  path+sha256 or by exact recomputation command, never
  by the word "cached"; any spec step whose object may
  not exist (class-group generator) gets its degenerate
  case written into the brief before CAS.
- Measure: slot log opens with export/exporter sha
  re-verification matching §1, the §2 recomputation
  lines, a C0 artefact sha (or C0 as first logged step
  ending `ok=1`), and exactly one light-spec §5
  terminal line; anything else is STOP `input_pin`.
