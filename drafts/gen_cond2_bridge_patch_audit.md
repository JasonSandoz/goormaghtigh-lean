# Audit: gen_cond2_bridge.py patches A1 (grh=null+certify) and A2 (span-equality)

Swarm14 8/10. Scope: read-only audit of the two main-agent patches in
`drafts/gen_cond2_bridge.py` (sha256 `6790db1b…c6f4` at audit time) against
`drafts/cond2_t6t8_bridge_queue.md` §1 and `drafts/cond2_bridge_t6t8_design.md`
§3 A1/A2. Light Python only: mutation copies under `/tmp/gen_cond2_audit/`,
`--out` always a `/tmp` path. No Lean, no git, no CAS, no repo file edited
except this audit. Nothing committed.

Inputs audited (sha256 prefixes): `stoll_q_t6_export.json` `9a4964c4…`,
`stoll_q_t8_export.json` `fca3a3c1…`, `t6_selmer_fast_v3.json` `b1567fed…`,
`t8_selmer_fast_v3.json` `24c65626…`; emitted
`h2_stoll_cond2_bridge.lean` `2f5b94d1…` (warnings for both patches present
at its lines 53–56, as required — flagged, not silently absorbed).

## Verdict

**Both patches are sound for the real t6/t8 inputs and every required
mutation refuses. One hardening gap (spec-level, not a live-input bug):
A1 gates on `certifyResult == 1` only — `certifyMode` is never checked.**
See Finding 1; recommend a one-line main-agent patch before this generator
is reused on any future Branch A curve. The currently emitted bridge is
unaffected (both Selmer files carry `certifyMode=2, certifyResult=1` as
ints, sha-pinned by the q headers).

## Patch A1 — `header.grh=null` accepted only with Selmer certify (L301–346)

Code reading:

- The relaxation is tightly scoped: `spec.branch == "A"` **and**
  `spec.grh is False` **and** `header.grh is None` **and** a Selmer file was
  passed **and** `selmer.certify_result == 1`. Branch B (C7/C13) and any
  non-null mismatch fall through to the original hard `Refuse`. Identity
  comparison (`is not`) means `grh=0`/`"false"` also refuse — no truthiness
  laundering.
- Defence in depth already present: the sha pin
  (`header.selmer_json_sha256` = sha256 of the Selmer file actually passed,
  L335–341) is checked before emit, so the certify backing cannot be
  swapped for a different Selmer file than the halving used; and L342–346
  independently refuse Branch A whenever `certifyResult != 1`, even if
  `grh=false` is written explicitly. The CLI also refuses a Branch A q
  export with no `--t*-selmer` at all (A3, L1115–1120), so `selmer is None`
  cannot reach the null branch via the CLI.
- The acceptance appends a warning that lands in the emitted header
  ("GRH-free status is sourced to Selmer certify, not the q header"), and
  the header additionally prints `certifyMode/Result` + certify log path
  (L886–889). Provenance is auditable from the artifact alone. Matches
  queue §1 exactly.

### Finding 1 (hardening, main to patch): certifyMode / type not gated

`validate_selmer` copies `certifyMode`/`certifyResult`/`certifyLog` from
provenance unchecked (L250–252), and A1 tests only `certify_result == 1`.
Probes (mutated Selmer + q header re-pinned to the mutated sha, so the sha
gate cannot mask the result) **all emitted, exit 0**:

| Probe | Result |
|---|---|
| `grh=null`, `certifyMode=1` (quotient certify), `certifyResult=1` | emitted |
| `grh=null`, `certifyMode=0` (no certify; inconsistent per generic verifier), `certifyResult=1` | emitted |
| `grh=null`, `certifyResult=true` (bool; `True == 1` in Python) | emitted |
| `grh` key deleted entirely (`.get` → `None`, same as null), certify 2/1 | emitted |

Why it matters: the emitted data section hardcodes "GRH-free
(bnfcertify=1)" for every Branch A curve (L535). Mode 1
(`bnfcertify(bnf,1)`, quotient only, units uncertified) or mode 0 with a
stray result field would not back that sentence, yet A1 would wave it
through. This is a gap in the queue §1 spec ("only if certifyResult == 1")
that the patch faithfully implemented, not a deviation from it — and no
current input triggers it (t6/t8 are mode 2 / result 1 / log present).
Suggested fix (main, light): in `validate_q` L342 gate (and the L309 null
branch), require `selmer.certify_mode == 2 and type(selmer.certify_result)
is int and selmer.certify_result == 1`, and require `"grh" in header`.
Until then, quote t6/t8 GRH-free status from the Selmer provenance
(mode 2/1 + certify logs), not from the generator gate alone.

## Patch A2 — span-equality in place of basis equality (L364–382)

Code reading:

- Original design A2 demanded `transpose(sigmaMatrix) == imSigmaBasis`;
  the landed t6/t8 exports carry an RREF basis instead. The patch accepts
  a non-identical basis only under
  `rank(cols) == rank(im) == rank(cols+im) == s` over GF(2). This is
  mathematically exact span equality: both spans have dimension `s` and
  their union-span also has dimension `s`, so the spans coincide. No
  approximation, no sampling.
- Shape is pinned before the rank test: `imSigmaBasis` must be `s ×
  localDim` bits (`check_matrix`, L364–366); `s` itself is already gated
  against the frozen kerDim spec and the Selmer kerDim (A3, L355–361).
- Crucially, `im_basis` is **discarded after the check** — it is never
  stored on the curve dict or emitted. The bridge enumerates im(σ) from
  `sigmaMatrix` columns (`cols`), which are still cross-checked
  entry-for-entry against the Selmer `stollSigma.sigmaMatrix`, `sigmaD0`
  and `testLabels` (L408–417). So the relaxation cannot change any emitted
  data; it only stops refusing a differently-based presentation of the
  same subspace. A5 simulation (`ker_sigma` trivial + enumeration
  distinctness, L499–511) independently forces `rank(cols) = s`.
- `gf2_rank` (L272–286) is a standard Gauss–Jordan; verified against
  brute-force span size on 2000 random 5×6 binary matrices, 0 mismatches.
- Acceptance appends the RREF warning to the emitted header. Correct
  discipline.

No finding against A2. One cosmetic note: the warning asserts "RREF basis"
for any span-equal non-identical basis (e.g. a row-xor basis also triggers
it); the load-bearing claim "span equality rank=s verified" is the part
that is checked, and it is true in all accepted cases.

## Mutation tests run (all `/tmp` copies, `--out` in `/tmp`)

Positive controls — must emit, did (exit 0):

| Case | Result |
|---|---|
| t6 baseline `grh=null`, Selmer certify 2/1, RREF imBasis | emitted, both warnings |
| t8 baseline (same shape) | emitted, both warnings |
| t6 `grh=false`, certify 2/1 | emitted, A2 warning only |
| t6 imBasis row0 ⊕= row1 (span-equal, not RREF, ≠ cols) | emitted, A2 warning |

Required refusals — must refuse, did (exit 1, nothing emitted, `--out`
untouched in every case):

| Mutation | Refusal |
|---|---|
| t6 `grh=true`, certify 2/1 | `A1 t6: header.grh=True != False` |
| t8 `grh=true`, certify 2/1 | `A1 t8: header.grh=True != False` |
| t6 `grh=null`, `certifyResult=0` (unpinned Selmer) | A1 grh refuse (fires before sha gate) |
| t6 `grh=null`, `certifyResult=0` (q re-pinned to mutated Selmer) | A1 grh refuse — not masked by sha |
| t6 `grh=null`, `certifyResult` deleted (re-pinned) | A1 grh refuse |
| t6 `grh=false`, `certifyResult=0` (re-pinned) | `A1 … GRH-free claim is not backed` (L342 gate) |
| t6 no `--t6-selmer` | A3 refuse (CLI guard) |
| C7 `grh=null` (Branch B) | `A1 C7: header.grh=None != False` — relaxation does not leak to Branch B |
| t6 imBasis row0 := 0 (rank drops) | `A2 … rank cols=3, im=2, union=3, s=3` |
| t6 imBasis row0 := e₀ ∉ span(cols) (span differs, full rank) | `A2 … rank cols=3, im=3, union=4, s=3` |
| t6 imBasis bit-flip [0][0] | `A2 … union=4` |
| t6 imBasis row2 := row1 (duplicate, rank s−1) | `A2 … im=2, union=3` |
| t8 imBasis row0 := 0 | `A2 t8 … im=2, union=3, s=3` |

Method note: re-serialising an unmutated Selmer JSON changes its bytes and
trips the sha pin, so unmutated-Selmer cases passed the original repo path;
mutated-Selmer cases re-pinned the q header to the mutated file's sha so
each refusal is attributable to the gate under test, not the pin. (First
harness draft got this wrong and produced sha refusals everywhere; rerun
above is the corrected one — the sha gate refusing byte-changed Selmer
files is itself the intended behaviour.)

## Recommendations to main

1. Apply the Finding 1 hardening (mode==2 + int result + `"grh" in
   header`) before reusing the generator for t4/t5 or any new Branch A
   curve; re-run the four probes above expecting A1 refusals. No re-emit
   needed for t6/t8 (inputs already mode 2/1; output bytes would not
   change, but `--check` after the patch would prove it).
2. A2 needs no change. If the design sheet is next touched, amend design
   §3 A2 wording from basis equality to span equality so the spec stops
   contradicting the (correct) code.

## Friction footer

- Slowed by: mutation harness initially re-serialised the Selmer JSON,
  silently changing its sha256 and making every case refuse at the pin —
  indistinguishable from a real gate refusal until the messages were read
  closely. Cost one full rerun.
- Guessed: that "main patches A1/A2" meant the two relaxations in
  `gen_cond2_bridge.py` `validate_q` (the only A1/A2-labelled grh/span
  code in the tree); queue §1 + design §3 corroborated it.
- Rule that would help: mutation-test briefs for sha-pinned pipelines
  should state the pin discipline up front — pass original paths for
  unmutated pinned files, and re-pin explicitly when mutating a pinned
  file, so refusals are attributable to the gate under test.
