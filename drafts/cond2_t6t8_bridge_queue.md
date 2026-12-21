# cond2 t6/t8 bridge emit queue — exact commands once `stoll_q_t8_export.json` lands

H2 swarm13 7/10. Queue sheet only: **no Lean, no git, no heavy CAS run by
author; nothing committed/pushed/submitted.** Design:
`drafts/cond2_bridge_t6t8_design.md`; generator: `drafts/gen_cond2_bridge.py`
(persisted, refuse-to-emit A1–A6, atomic write, `--check` never writes).
Target: regenerate whole `drafts/h2_stoll_cond2_bridge.lean` (currently
C7/C13 only, pre-generator header; v3 check EXIT:0,
`drafts/check_20261219_cond2_bridge_v3.log`).

## 0. State at writing (2026-12-20 ~01:19 PST, read off disk)

- t6 DONE and waiting: `drafts/stoll_q_t6_export.json`
  sha256 `9a4964c42f8fc78d2288681e4cfe5300e2f89d3cf92045d7b3608fb8802a3144`,
  `cond2_tag=q_computed`, cond2=true, `cond2_excluded_in_Y=[]`, acceptance
  all true, branch A, disk 4/0, `constancy_at_mod=4`, N_pair [610,620],
  depth 4, |Y|=4, synthetic=false,
  `header.selmer_json_sha256=b1567fed…f4b6` = sha256 of
  `drafts/t6_selmer_fast_v3.json` ✓. Verifier PASS on record:
  `drafts/stoll_q_t6_verify.log` (`RESULT stoll_q_verifier t=6 s=3
  rankSigma=3 cond2=1 claimed=1 excluded=0 consistent=1 ok=1`,
  VERIFY_EXIT:0).
- t8 NOT landed: no `drafts/stoll_q_t8_export.json`; prod halving
  (`drafts/halving_t8_prod_v6_n1280_20261220.log`) still mid-tree at
  writing. `drafts/stoll_q_t8_diag_v6_n1400_export.json` exists and even
  verifier-PASSes (`drafts/stoll_q_t8_diag_v6_n1400_verify.log`), but it
  is a **diag** export (N_pair [1400,1410]) — never feed it to the
  generator as the t8 input, never rename it to the prod path.
- Selmer inputs frozen: `drafts/t6_selmer_fast_v3.json`
  (`b1567fed29fb2a190903ba299c8d5ad651b07043438e6aaaace05777a3f8f4b6`,
  kerDim=s=3, localDim 13, d0Coords [1,1,0], depUsed=1, isoUsed=0,
  certifyMode/Result 2/1) and `drafts/t8_selmer_fast_v3.json`
  (`24c656263ccf59b92d39ab6b445c33f369e1548bf5567e4ad72a99f17de5f781`,
  kerDim=s=3, localDim 17, d0Coords [1,0,1], depUsed=0, isoUsed=0,
  certify 2/1). Selmer verifier logs: `drafts/t6_v3_verify.log`,
  `drafts/t8_v3_verify.log`. **Never** the v2 Selmer JSONs (s=1 vacuous).
- C7/C13 inputs unchanged: `drafts/stoll_q_c7_export.json`,
  `drafts/stoll_q_c13_export.json` (no `--c7-selmer`/`--c13-selmer` in
  the canonical command; generator derives d0Coords as unique preimage
  and flags the missing s=kerDim cross-check in the emitted header —
  expected warning, not a failure).

## 1. ⚠️ Pre-gate: generator A1 will REFUSE both Branch A exports as-is

The halving driver writes `header.grh = null` for Branch A (t6 RESULT
line: `GRH=unknown`; verified in the landed t6 export) because GRH
status lives in the Selmer certify provenance, not the driver.
`gen_cond2_bridge.py` A1 requires `header.grh is False` for t6/t8
(frozen spec `grh=False`), so the §3 command today exits 1 with
`REFUSE A1 t6: header.grh=None != False` and emits nothing. This is a
generator/driver schema mismatch, **not** a data problem: do not edit
the export JSON (its sha256 is pinned in the verifier log and will be
pinned in the bridge header), and do not reach for `--allow-synthetic`
(it does not bypass the grh gate, and is banned for prod emit, §5).

Fix slot (light Python, before §3; disjoint from the emit itself):
patch `validate_q` in `drafts/gen_cond2_bridge.py` so that for Branch A
`header.grh is None` is accepted **only if** the passed Selmer file has
`certifyResult == 1` (already A1-checked separately), appending a
generator warning that lands in the emitted header, e.g.
`t6: header.grh=null in export; GRH=false taken from Selmer
certifyResult=1 (bnfcertify log …)`. `header.grh is True` for t6/t8
must still hard-refuse; `grh=None` with no Selmer file or
certifyResult≠1 must still hard-refuse. C7/C13 behaviour unchanged
(their exports carry real booleans). Re-run the design §3 mutation
tests after the patch (bit-flip ⇒ A4/A5 refuse; truncated Y ⇒ refuse;
v2 Selmer as `--t6-selmer` ⇒ A3 refuse) and record them in the slot
report. If main instead prefers a driver re-export with `grh=false`,
that is a heavy-CAS rerun decision for Jason/main — not assumed here.

## 2. Gates before emit (all must hold; any failure = stop, §5)

1. `drafts/stoll_q_t8_export.json` exists from the prod run, with its
   RESULT line on record (`cond2=1 tag=q_computed … stable=1 calib=1`,
   GRH=unknown expected per §1) and `header.selmer_json_sha256` =
   `24c65626…f781` (the v3 t8 Selmer above). A different pin means the
   halving used a re-exported Selmer: stop and adjudicate, do not just
   swap the `--t8-selmer` path.
2. Slot V verifier PASS for t8, same turn the export lands (t6 already
   has it; C7/C13 still owe theirs — extending the file must not
   launder that, and the generated header keeps flagging it):

   ```sh
   cd ~/workspace/goormaghtigh-lean
   { sha256sum drafts/stoll_q_t8_export.json
     python3 drafts/stoll_q_verifier.py drafts/stoll_q_t8_export.json \
       drafts/t8_selmer_fast_v3.json; echo "VERIFY_EXIT:$?"
   } 2>&1 | tee drafts/stoll_q_t8_verify.log
   ```

   Require `RESULT stoll_q_verifier t=8 s=3 rankSigma=3 cond2=1
   claimed=1 excluded=0 consistent=1 ok=1` and `VERIFY_EXIT:0`.
   (Re-run the t6 analogue only if the t6 export bytes changed; its
   log already binds sha256 `9a4964c4…a3144`.)
3. §1 generator patch landed + mutation tests recorded.
4. Selmer-only gate pre-check (light, emits nothing; catches a swapped
   or v2 Selmer file before the real emit):

   ```sh
   python3 drafts/gen_cond2_bridge.py \
     --t6-selmer drafts/t6_selmer_fast_v3.json \
     --t8-selmer drafts/t8_selmer_fast_v3.json
   ```

   Require two `RESULT selmer-only … s=3 kerDim=3 … gates=PASS
   emitted=nothing` lines (t6 localDim=13 depUsed=1, t8 localDim=17
   depUsed=0, sha256s as §0), exit 0.

## 3. Emit (exact command; light Python, any agent)

Default is **both curves in one emit** once t8 lands — no t6-only
intermediate regeneration (avoids a second header churn + second
serialized Lean check for the same finite layer). Run from repo root:

```sh
cd ~/workspace/goormaghtigh-lean
sha256sum drafts/h2_stoll_cond2_bridge.lean   # pre-emit bytes, for the diff audit
python3 drafts/gen_cond2_bridge.py \
  --c7 drafts/stoll_q_c7_export.json \
  --c13 drafts/stoll_q_c13_export.json \
  --t6 drafts/stoll_q_t6_export.json --t6-selmer drafts/t6_selmer_fast_v3.json \
  --t8 drafts/stoll_q_t8_export.json --t8-selmer drafts/t8_selmer_fast_v3.json \
  --out drafts/h2_stoll_cond2_bridge.lean
echo "GEN_EXIT:$?"
```

Require exit 0 and a RESULT line of the shape
`RESULT emitted drafts/h2_stoll_cond2_bridge.lean sha256=<new>
C7(s=1,|Y|=4,d0Coords=[1]) C13(s=2,|Y|=4,d0Coords=[1, 1])
t6(s=3,|Y|=4,d0Coords=[1, 1, 0]) t8(s=3,|Y|=<n>,d0Coords=[1, 0, 1])
warnings=<k>` — t8 |Y| is whatever the prod export carries (4 if it
matches t6/diag shape; >512 would auto-split `cond2_t8` per element,
design §4, and must be flagged to main before the Lean slot).
Expected warnings: C7/C13 no-Selmer-file d0Coords derivation (×2) and,
after the §1 patch, grh=null notices for t6/t8 (×2). Any other warning
(Y duplicates, Y missing 0/σ(D0)) = stop and report, do not proceed to
§4 on autopilot.

Then immediately, same slot:

```sh
# A6 determinism: regenerate in memory, diff vs emitted file
python3 drafts/gen_cond2_bridge.py --check \
  --c7 drafts/stoll_q_c7_export.json \
  --c13 drafts/stoll_q_c13_export.json \
  --t6 drafts/stoll_q_t6_export.json --t6-selmer drafts/t6_selmer_fast_v3.json \
  --t8 drafts/stoll_q_t8_export.json --t8-selmer drafts/t8_selmer_fast_v3.json \
  --out drafts/h2_stoll_cond2_bridge.lean
echo "CHECK_EXIT:$?"   # require: RESULT check PASS … byte-identical, exit 0

# Churn audit vs pre-emit file (keep a copy before §3 if main wants the diff):
grep -nE '^theorem|^def (sigma|qSet|testLabels|zero)' drafts/h2_stoll_cond2_bridge.lean
grep -nE 'sorry|admit|native_decide|unsafe' drafts/h2_stoll_cond2_bridge.lean
```

Churn expectations (design §1): C7/C13 data/theorem sections
byte-identical to pre-emit; only the header (now names the generator,
frozen inputs incl. t6/t8 sha256s, depUsed=1 at t6, pending gates),
the `allCoeffs` docstring (s≤3), `zero13`/`zero17`, and the new
t6/t8 sections differ. New names must include, per curve:
`sigmaCols6/8 sigmaD0_6/8 pi2Gamma6/8 qSet6/8 testLabels6/8` and
theorems `shape_t6 cond1_t6 ker_sigma_t6_trivial sigmaD0_t6_eq
cond2_t6 cond2_t6_excluded im_sigma_t6_enumeration` (+ t8 analogues;
14 new, 26 total). The sorry/native_decide grep must hit only prose,
if anything. If the C7/C13 sections moved, stop — do not hand-merge.

## 4. Serialized Lean check + axiom gate (MAIN AGENT ONLY)

One Lean job at a time, ever (agents.md Lean rule); swarm quiesced,
free-memory preflight first. No subagent runs this. Same slot, in
order: (a) check, (b) axioms, (c) mutations on /tmp copies only.
Log names use the run date; bind EXIT:0 to exact bytes via sha256
(v3-audit lesson), mirroring `check_20261219_cond2_bridge_v3.log` /
`check_20261219_cond2_axioms.log` header shape:

```sh
cd ~/workspace/goormaghtigh-lean
# (a) finite-layer check — imports nothing, decide +kernel only
{ echo "file: drafts/h2_stoll_cond2_bridge.lean"
  date -u +%FT%TZ; sha256sum drafts/h2_stoll_cond2_bridge.lean
  lean --version; free -h
  start=$(date +%s); timeout 600 lean drafts/h2_stoll_cond2_bridge.lean
  echo "EXIT:$?"; echo "elapsed_seconds: $(( $(date +%s) - start ))"
} 2>&1 | tee drafts/check_$(date +%Y%m%d)_cond2_bridge_t6t8.log

# (b) axiom gate: concatenated copy in /tmp, repo file untouched
cp drafts/h2_stoll_cond2_bridge.lean /tmp/cond2_t6t8_axiom_check.lean
for thm in shape_c7 shape_c13 cond1_c7 cond1_c13 \
           ker_sigma_c7_trivial ker_sigma_c13_trivial \
           sigmaD0_c7_eq sigmaD0_c13_eq cond2_c7_im_eq_pi2Gamma \
           cond2_c13 cond2_c13_columns_excluded im_sigma_c13_enumeration \
           shape_t6 cond1_t6 ker_sigma_t6_trivial sigmaD0_t6_eq \
           cond2_t6 cond2_t6_excluded im_sigma_t6_enumeration \
           shape_t8 cond1_t8 ker_sigma_t8_trivial sigmaD0_t8_eq \
           cond2_t8 cond2_t8_excluded im_sigma_t8_enumeration; do
  echo "#print axioms GoormaghtighH2StollCond2.$thm" \
    >> /tmp/cond2_t6t8_axiom_check.lean
done
{ sha256sum drafts/h2_stoll_cond2_bridge.lean
  timeout 600 lean /tmp/cond2_t6t8_axiom_check.lean; echo "EXIT:$?"
} 2>&1 | tee drafts/check_$(date +%Y%m%d)_cond2_t6t8_axioms.log
```

(If `cond2_t8` was split per element for |Y|>512, substitute the
`cond2_t8_<i>` names in the loop; if plain `lean` is not on PATH in
main's shell, use the same binary/LEAN_PATH as the v3 log header —
do not improvise a lake build for this import-free file.)

Axiom expectations (design §5): most theorems "does not depend on any
axioms"; `cond2_*`/`cond2_*_excluded` may depend on `propext` only
(quote as-is, never round to "no axioms"). Red flags = stop and
diagnose, no claim: `sorryAx`, `Lean.ofReduceBool`, `Classical.choice`,
`Quot.sound`, or any axiom on `shape_*`/`ker_sigma_*`/`sigmaD0_*_eq`.

(c) Mutation sanity, same slot, /tmp copies only (proves the s=3 check
can fail): flip one `true` in `sigmaCols6` ⇒ `ker_sigma_t6_trivial` or
`sigmaD0_t6_eq` must fail EXIT:1; append a non-π₂(Γ) im-σ element to
`qSet6` ⇒ `cond2_t6` must fail. Record both EXITs in the slot report.

Claim wording only after (a) EXIT:0 + (b) clean + §2 gates on record,
labels in the same sentence (design §5): "t6/t8 cond1+cond2 finite
checks Lean-checked (decide +kernel, axioms ⊆ {propext}), q_computed,
|Y|=…, constancy mod4, unconditional (bnfcertify=1; t6 depUsed=1),
Q-verifier PASS — finite layer only; S1a/S1b/S1c + Coleman remain
labelled, neither curve closed." Then update STATUS/plan/README/
OBLIGATIONS/agents.md per standing rule. Nothing committed/pushed
without Jason approval.

## 5. Refuse / stop conditions (do not work around)

- Generator exits nonzero (`REFUSE A1…A6 … RESULT refused; nothing
  emitted, --out untouched`): report the exact REFUSE line to main;
  never hand-edit the `.lean`, the export JSON, or the Selmer JSON to
  make it pass. In particular A3 (s≠kerDim=3) means a vacuous/stale
  export — the v2 lesson — and A1 grh/disk/tag/acceptance/selmer-pin
  mismatches are status changes for human adjudication, not
  transcription details.
- `--allow-synthetic` and `--allow-y-missing-pi2` are **banned** for
  the prod emit (dry-run flags only, and even then the output must
  not overwrite `drafts/h2_stoll_cond2_bridge.lean` — use a /tmp
  `--out`). A synthetic or π₂(Γ)-missing Y reaching the bridge file
  is a stop-the-line event.
- t8 input is the diag export, a renamed diag export, or any export
  whose `header.selmer_json_sha256` ≠ `24c65626…f781`: refuse (§2.1).
- Verifier (§2.2) not `ok=1`/EXIT:0, or Selmer-only pre-check (§2.4)
  not clean: no emit, even though the generator might pass — Slot V
  is an independent gate, not redundant with A1–A6.
- `--check` drift, C7/C13 section churn, unexpected warnings, or
  sorry/native_decide grep hits outside prose: stop before §4.
- Lean EXIT≠0, timeout, or axiom red flag: diagnose as elaboration
  vs data (A5 simulation means data was pre-verified; a failure is
  elaboration/decide-reducibility — pre-registered fallbacks are
  design §2 Nodup-drop and §4 per-element split, both via generator
  change + re-emit + re-check, never hand-edits or tactic swaps to
  `simp`/plain `decide`/`native_decide`).
- Any step requiring commit/push/submit: out of scope for this queue;
  Jason approval first, always.

## Friction footer

- Slowed by: the brief assumed the only missing input was
  `stoll_q_t8_export.json`, but the landed t6 export already proves
  the §3 command would refuse on `header.grh=null` (driver writes
  GRH=unknown; generator A1 demands `false`) — that schema mismatch
  had to be discovered by reading the export against the generator
  source, since neither the design sheet nor the generator docstring
  mentions the null case.
- Guessed: t8 prod export will carry the same header shape as t6
  (grh=null, disk 4/0, constancy_at_mod=4, |Y| small) since it is the
  same driver; if it lands with `grh=false` already, §1's patch is
  still harmless (accepts both), but if |Y| or the constancy shape
  differs, §3's expected RESULT line needs main's eyes before §4.
- Rule that would help: when a driver cannot know a header field, it
  should write the field's provenance pointer (e.g.
  `grh: {"from": "selmer.certifyResult"}`) or omit-and-document in
  the RESULT line, and generator specs should be dry-run against the
  first landed export of each branch the same turn it lands — a
  `--check`-style refuse on real data is a queue-blocking surprise
  that a one-line selmer-only/emit dry-run would have surfaced days
  earlier.
