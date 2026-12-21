# swarm110 — t17 v4 pre-dispatch fixes: exact edits + repin

Date: 2026-12-21. Light only: no git/Lean/heavy/GHA/CAS run by
author; read/grep/sha256 only. This file is the only write.
Source spec: `drafts/swarm110_t17_iso_routeA.md` §5 (two fixes).
**Do not apply from this lane** — another lane may own the files;
this sheet is the exact edit text for whoever applies, in one
bundle, before dispatch. Nothing here changes mathematics,
caps (toy 120 / exporter 900 / verifier 300 / inner 1500 /
60 min), enumeration, or the exact test.

Current pins (recomputed this slot, match swarm110 §3):

| file | sha256 |
|---|---|
| `drafts/t17_selmer_fast_v4.gp` | `9bc59063fab9dabec5567d00bed5030b4e802e20b7711a2f62408928e30e3c8a` |
| `drafts/verify_t17_v4.py` | `a4d4c2c73ddbb0ffa1f1f0f292646a2e759fc3df69248dfdbc8ec4dffee84ddb` |
| `drafts/t17_v4_dispatch.py` | `2a6b31b9bd85b5647e2bc778a7d61efbd54478b00c22e4a0239d9dff8f57d580` |

Until the fixed bundle runs: quote whole — t17 GRH-conditional
(certifyMode=0/certifyResult=0), kerDim=5, **kerDimUpper=7**,
isoUsed=2, threshold=14, slack=9, cond1=1, sigma_rank=35/35.
`delta_paid=0`, `closes=0`; H2 open.

## Fix 1 — provenance naming in `drafts/t17_selmer_fast_v4.gp`

### 1a. JSON emit (the load-bearing edit, lines 1340–1346)

Problem: `provenance.script` says `t17_selmer_fast_v3.gp` while
`provenance.sha256` is hashed from the v4 file (line 1291:
`sha256sum drafts/t17_selmer_fast_v4.gp`), and `provenance.flags`
unconditionally carries "iso ALGEBRAIC-B2a per family" — wrong
labelling exactly in the isoUsed=0 outcome the slot is buying.
Verifier only requires script non-empty and ALGEBRAIC-B2a in
flags when iso witnesses exist (`verify_t17_v4.py:468,988`), so
the mislabel passes verification today.

Edit: insert immediately **before** `json = Str(` (line 1339):

```gp
witFlag = if(isoUsed==0,
  "beta witnesses point/quadpair/divpoly EXACT-divisor (exact-component ideallog exporter-asserted where tagged), no iso rows, isotropy asserted in-script",
  "beta witnesses point/quadpair/divpoly EXACT-divisor or iso ALGEBRAIC-B2a per family, isotropy asserted in-script");
```

(`isoUsed` is final by then: incremented only at line 1134,
JSON built after all places. GP `if(c,a,b)` returns the branch
value; `witFlag` is a plain string, no escaping needed — no
quotes/backslashes in either branch.)

Then replace lines 1340–1341

```gp
  "{"schemaVersion":2,"schema":"t17-selmer-fast-v2"",
  ","provenance":{"tool":"PARI/gp (version in log)"",
  ","script":"drafts/t17_selmer_fast_v3.gp","sha256":"", sha, """,
```
(shown unescaped; in-file every `"` is `\"`)

with identical text except `v3` → `v4` in the script value:

```
  ",\"script\":\"drafts/t17_selmer_fast_v4.gp\",\"sha256\":\"", sha, "\"",
```

and in line 1346 replace the segment

```
; ambient by construction; norm EXACT; beta witnesses point/quadpair/divpoly EXACT-divisor or iso ALGEBRAIC-B2a per family, isotropy asserted in-script; pairing rows
```

with

```
; ambient by construction; norm EXACT; ", witFlag, "; pairing rows
```

i.e. the flags argument becomes three Str pieces:
`",\"flags\":\"field EXACT (nfinit); class/units ", certFlag,
"; ambient by construction; norm EXACT; ", witFlag,
"; pairing rows THEORY-BRIDGE-B2a; ..."` (rest of line 1346
byte-identical). Keep `THEORY-BRIDGE-B2a/B2b/B3` tokens —
verifier requires all three in flags regardless of iso
(`verify_t17_v4.py:479-482`); only the bare `ALGEBRAIC-B2a`
witness-family claim becomes conditional. Do **not** touch
`certFlag` (GRH-CONDITIONAL wording is correct and verifier-
checked), `"schema":"t17-selmer-fast-v2"` (that is
schemaVersion=2, not the exporter version), or the sha line
(full `sha256sum` output `"<hash>  <path>"`; verifier accepts
the 64-hex prefix, Fix 2 checks it against the pin).

### 1b. Header/comment stale names (same edit, zero risk)

- Line 27 run command: `gp -q drafts/t17_selmer_fast_v3.gp >
  drafts/pari_20261219_t17_selmer_fast1.log` →
  `gp -q drafts/t17_selmer_fast_v4.gp >
  drafts/pari_<YYYYMMDD>_t17_selmer_v4.log` (keep the
  `PATH=... timeout 900` prefix and `echo EXIT:$?`).
- Lines 1067–1068: `DEBUG v3 rowFast` / `DEBUG v3 rowDirect`
  → `DEBUG v4 ...` (cosmetic; do it now while the pin churns
  anyway, never as a separate repin).
- **Keep** line 2 ("Byte copy of v3 (2dfc778f) + ...") and
  lines 5–7 (make_exporter generation command naming the v3
  output): those are true history, not provenance claims.
  After the edit, `grep -n v3 drafts/t17_selmer_fast_v4.gp`
  must return exactly lines 2 and 7 (line numbers may shift
  by the +3 witFlag lines) — that grep is the acceptance
  test for Fix 1b.

No other exporter change. In particular do not "fix"
`expectedKerDim=5`, the hard-coded `/35` in RESULT
sigma_rank, or exact cap 120 in this bundle (swarm110 §2/§6:
report-and-recompute items, not pre-dispatch edits).

## Fix 2 — driver acceptance in `drafts/t17_v4_dispatch.py`

Problem: `run_slot` (lines 128–141) gates only cert tag,
isoUsed=0, exactCertAccepted>0, kerDim≤7, gate, and verifier
substring `"PASS"` (which a FAIL line containing PASS elsewhere,
or PASS with the ALGEBRAIC-B2a warning, would satisfy in
spirit). Swarm110 §6 checklist must be machine-checked in-slot,
not eyeballed from slot.log after quoting.

### 2a. Factor acceptance into a pure, self-testable function

Add `import json` to the imports. Insert before `run_slot`:

```python
def iget(f, k):
    try:
        return int(f[k])
    except (KeyError, TypeError, ValueError):
        return None

def accept(f, data, exp_out, ver_out):
    """Return list of acceptance failures ([] = isoUsed=0 success).
    f: parsed exporter RESULT dict; data: parsed v4 JSON;
    exp_out/ver_out: exporter/verifier stdout."""
    bad = []
    def req(cond, msg):
        if not cond:
            bad.append(msg)
    ker, upper = iget(f, "kerDim"), iget(f, "kerDimUpper")
    req(f.get("cert") == "exact-component-v4", "cert tag")
    req(f.get("schemaVersion") == "2", "schemaVersion")
    req(iget(f, "isoUsed") == 0, "isoUsed!=0")
    req((iget(f, "exactCertAccepted") or 0) > 0,
        "exactCertAccepted=0")
    req(ker is not None and ker <= 7, "kerDim>7/absent")
    req(upper is not None and upper == ker,
        "kerDimUpper!=kerDim")
    req(f.get("gate") == "PASS_threshold", "gate")
    req(iget(f, "threshold") == 14, "threshold")
    req(iget(f, "cond1") == 1, "cond1")
    req(iget(f, "Md0ok") == 1, "Md0ok")
    req(iget(f, "certOk") == 1, "certOk")
    req(iget(f, "g0ok") == 1, "g0ok")
    req(iget(f, "certifyMode") == 0
        and iget(f, "certifyResult") == 0,
        "certify label drift (GRH expected)")
    req(iget(f, "depUsed") is not None
        and iget(f, "depUsed") >= 0, "depUsed absent")
    req(iget(f, "exactTests") is not None
        and 1 <= iget(f, "exactTests") <= 120, "exactTests")
    req(iget(f, "exactMs") is not None
        and iget(f, "exactMs") >= 0, "exactMs absent")
    req(f.get("json") == "drafts/t17_selmer_fast_v4.json",
        "json path")
    req("iso-completing" not in exp_out, "iso-completing line")
    req("place v=2 span=16/16" in exp_out, "v=2 span!=16/16")
    # JSON cross-checks (RESULT alone never suffices)
    prov = data.get("provenance") or {}
    req(prov.get("script") == "drafts/t17_selmer_fast_v4.gp",
        "provenance.script")
    req(str(prov.get("sha256", "")).startswith(EXPORTER_PIN),
        "provenance.sha256 != EXPORTER_PIN")
    req("ALGEBRAIC-B2a" not in str(prov.get("flags", "")),
        "flags still claim ALGEBRAIC-B2a")
    req("GRH-CONDITIONAL" in str(prov.get("flags", "")),
        "flags lost GRH label")
    req(data.get("t") == 17 and data.get("isoUsed") == 0,
        "json t/isoUsed")
    req(data.get("kerDim") == ker
        and data.get("kerDimUpper") == ker, "json kerDim")
    req(data.get("depUsed") == iget(f, "depUsed"),
        "json depUsed mismatch")
    req("pairingPool" not in data
        and "isoPoolLabels" not in data, "iso pool keys present")
    wits = data.get("localWitnesses") or []
    req(not any(w.get("family") == "iso" for w in wits),
        "iso witness present")
    exact = [w for w in wits if w.get("family") == "divpoly"
             and "exact-component ideallog"
             in str(w.get("squareCertificate", ""))]
    req(len(exact) >= 1, "no exact witness row")
    for w in exact:
        req(set(w) == {"v", "family", "coeffs",
                       "squareCertificate"},
            "exact witness key set")
        req(w["squareCertificate"] ==
            "f mod P square in Q_v[y]/(P), exact-component "
            "ideallog, exporter-asserted",
            "exact cert text")
    # verifier: PASS, 0 errors, no ALGEBRAIC-B2a warning
    req(re.search(r": PASS \(0 errors, \d+ warnings\)",
                  ver_out) is not None, "verifier not PASS/0err")
    req("ALGEBRAIC-B2a" not in ver_out, "verifier B2a warning")
    req("ERROR:" not in ver_out, "verifier ERROR line")
    return bad
```

Notes for the applier, do not improvise around them:

- `sigma_rank` is deliberately **not** gated to `35/35`:
  denominator is hard-coded in the exporter and kerDim may
  legitimately recompute ≠5 (bounded by old kerDimUpper=7);
  cond1=1 + verifier + JSON `stollSigma` are the checks, and
  kerDim≠5 triggers swarm110 §6 recomputation before quoting,
  not slot rejection. Same reason kerDim gate stays `<=7`,
  never `==5`.
- `exactTests` gate is `1..120` (code cap), **not** `<=63`:
  63 is the expected budget, span-shift may legitimately
  exceed it (swarm110 §2); driver RESULT extra (2b) prints
  the count so `63<exactTests<=120` gets its audit note.
- Exact-witness count gate is `>=1`, not `==2` and not
  `==exactCertAccepted`: the counter includes reserve accepts
  that may never fill span; count is reported (2b), and
  span=16/16 + isoUsed=0 is the real discharge condition.
- GRH/exporter-asserted verifier warnings are expected;
  warning **count** is not gated, only `0 errors` + absence
  of ALGEBRAIC-B2a anywhere in verifier output.

### 2b. Rewire `run_slot` tail (replace lines 128–141)

Current order runs verifier last but checks acceptance before
it; new order: exporter RESULT → JSON load → verifier →
single `accept(...)` verdict. Replace from `ok = (...)`
through the final `result("run-slot", 1, ...)` / `return 0`
with:

```python
    try:
        data = json.loads(OUT.read_text())
    except (OSError, ValueError) as e:
        result("run-slot", 0, f"JSON unparsable {e}")
        return 1
    rc, vout = run([sys.executable,
                    str(VERIFIER.relative_to(ROOT)),
                    str(OUT.relative_to(ROOT))], VERIFIER_CAP)
    if rc != 0:
        result("run-slot", 0, f"verifier rc={rc}")
        return 1
    bad = accept(f, data, out, vout)
    if bad:
        result("run-slot", 0, "acceptance " + ";".join(bad))
        return 1
    exact_rows = sum(
        1 for w in data.get("localWitnesses", [])
        if "exact-component ideallog"
        in str(w.get("squareCertificate", "")))
    result("run-slot", 1,
           extra=f" kerDim={f['kerDim']} isoUsed=0"
                 f" exactCertAccepted={f['exactCertAccepted']}"
                 f" exactRows={exact_rows}"
                 f" exactTests={f['exactTests']}"
                 f" exactMs={f['exactMs']}"
                 f" depUsed={f['depUsed']} GRH=1")
    return 0
```

(`out` is still exporter stdout at that point — rename the
verifier capture to `vout` exactly as shown, or `accept`
checks the wrong text. Toy gate, stale-JSON unlink, JSON
sha256 print, pin gate: unchanged. Partial outcome
isoUsed=1 still fails closed here with `isoUsed!=0` in the
fail string — that is a finding to quote as
kerDimUpper=kerDim+1 from slot.log, not a driver success;
do not add a partial-ok path.)

Also update the module docstring Acceptance paragraph
(lines 26–32) to name the new gates in one sentence —
"acceptance = accept(): RESULT fields (cond1/Md0ok/certOk/
g0ok=1, kerDimUpper=kerDim, depUsed/exactTests/exactMs
reported, certify 0/0) + JSON (provenance v4+pin, no iso
witness/pool keys, exact cert text) + verifier PASS 0 errors
no ALGEBRAIC-B2a" — so the next reader doesn't re-derive §6.

### 2c. Self-test mutations (replace `self_test` body)

Keep the existing parse/gate asserts; add a synthetic
all-good triple and one mutation per gate class. The fake
RESULT must carry every gated field or `accept` correctly
rejects the fixture itself:

```python
    fake = ("RESULT t17_selmer cert=exact-component-v4 "
            "schemaVersion=2 kerDim=5 threshold=14 "
            "kerDimUpper=5 gate=PASS_threshold Md0ok=1 "
            "certOk=1 certifyMode=0 certifyResult=0 "
            "sigma_rank=35/35 cond1=1 g0ok=1 isoUsed=0 "
            "depUsed=0 exactCertAccepted=2 exactTests=40 "
            "exactMs=123 json=drafts/t17_selmer_fast_v4.json\n")
    f = parse_result(fake)
    data = {"t": 17, "isoUsed": 0, "kerDim": 5,
            "kerDimUpper": 5, "depUsed": 0,
            "provenance": {
                "script": "drafts/t17_selmer_fast_v4.gp",
                "sha256": EXPORTER_PIN + "  drafts/x.gp",
                "flags": "GRH-CONDITIONAL; no iso rows"},
            "localWitnesses": [{
                "v": 2, "family": "divpoly", "coeffs": [0, 1],
                "squareCertificate":
                    "f mod P square in Q_v[y]/(P), "
                    "exact-component ideallog, "
                    "exporter-asserted"}]}
    exp = "place v=2 span=16/16\n" + fake
    ver = "drafts/t17_selmer_fast_v4.json: PASS (0 errors, 2 warnings)\n"
    assert accept(f, data, exp, ver) == []
    import copy
    muts = [
        (dict(f, cond1="0"), data, exp, ver),
        (dict(f, kerDimUpper="7"), data, exp, ver),
        (dict(f, exactTests="121"), data, exp, ver),
        (f, {**data, "pairingPool": []}, exp, ver),
        (f, data, exp + "iso-completing\n", ver),
        (f, data, exp, ver + "warning: ALGEBRAIC-B2a\n"),
        (f, data, exp, ver.replace("0 errors", "1 errors")),
    ]
    for mf, md, me, mv in muts:
        assert accept(mf, md, me, mv), "mutation accepted"
    bad_prov = copy.deepcopy(data)
    bad_prov["provenance"]["script"] = \
        "drafts/t17_selmer_fast_v3.gp"
    assert accept(f, bad_prov, exp, ver)
    result("self-test", 1,
           extra=f" mutations={2 + len(muts) + 1} gate_checked=1")
    return 0
```

(`import copy` at top with the other imports instead of
inline if the applier prefers; either is fine, one place
only. Fixture `sha256` uses the live `EXPORTER_PIN`, so the
self-test stays green across the repin in §3 — that is
intentional, and is also why the pin-drift gate in `gate()`
must remain the thing that catches a stale pin.)

## 3. Repin procedure (order matters, one bundle)

1. Apply Fix 1 to the exporter. Nothing else in that file.
2. `sha256sum drafts/t17_selmer_fast_v4.gp` → new hash H.
   In `drafts/t17_v4_dispatch.py` replace `EXPORTER_PIN`
   (lines 51–52, split-string form: first 41 hex chars,
   then remaining 23) with H in the same split form.
   `VERIFIER_PIN` unchanged (`a4d4c2c7...84ddb`) — verifier
   is not edited in this bundle; if anyone touches it, its
   pin is repinned the same way and `--self-test` on the
   verifier re-run, or the bundle stops.
   Driver itself is unpinned (it is the pin holder); Fix 2
   edits need no repin beyond step 2.
3. Apply Fix 2 (2a–2c + docstring) to the driver.
4. Light preflight (main only, no CAS):
   ```sh
   cd ~/workspace/goormaghtigh-lean
   grep -n v3 drafts/t17_selmer_fast_v4.gp   # only history lines 2,7(+3)
   PYTHONDONTWRITEBYTECODE=1 python3 -c \
     "compile(open('drafts/t17_v4_dispatch.py').read(),'d','exec')"
   python3 drafts/t17_v4_dispatch.py --check      # RESULT ok=1, pins printed = H + a4d4...
   python3 drafts/t17_v4_dispatch.py --self-test  # RESULT ok=1 mutations=10
   python3 drafts/verify_t17_v4.py --self-test    # PASS
   python3 drafts/t17_v4_dispatch.py --print      # dispatch text unchanged
   ```
   `--check` printing `pin exporter sha256=H` equal to the
   new `EXPORTER_PIN` is the repin proof; a drift refusal
   (`ok=0 fail=exporter pin drift...`) means step 2 was
   skipped or H was taken pre-edit — stop, do not dispatch
   around it, do not edit the pin to match an unreviewed
   exporter.
5. Review the diff as exactly: exporter (witFlag + script
   v4 + flags segment + header/DEBUG names), driver
   (EXPORTER_PIN + import json/copy + iget/accept + run_slot
   tail + self_test + docstring sentence). Any other hunk =
   out of bundle, split it out.
6. Only then commit/push bundle + dispatch per swarm110 §4
   (`gh workflow run heavy-slot.yml --ref
   Goormaghtigh.goormaghtigh_conjecture.R1.H2 -f kind=python
   -f target=drafts/t17_v4_dispatch.py -f args="--run-slot"
   -f inner_timeout_seconds=1500 -f timeout_minutes=60`).
   Wrong-ref runs are vacuous. In-slot toy gate unchanged.

If main instead dispatches **unfixed** (pin churn judged
worse): swarm110 §5 fallback stands — record beside every
quoted RESULT that provenance.script/flags are stale v3
wording, and apply §6 acceptance by hand from slot.log/JSON.
This sheet's recommendation: fix first; both edits are
mechanical, the repin is one hash, and a mislabelled
provenance on the one export meant to retire iso quoting
will be re-litigated at every later audit.

## 4. What success then looks like (unchanged from swarm110 §6)

Driver `RESULT t17_v4_dispatch mode=run-slot ok=1` with
kerDim (recomputed, ≤7, not assumed 5), isoUsed=0,
exactCertAccepted/exactRows/exactTests/exactMs/depUsed
printed, GRH=1; JSON sha256 in slot.log; verifier PASS
0 errors, no ALGEBRAIC-B2a warning. Only then may bare
kerDim be quoted as exact s for t17 (GRH label still
applies); span 4/5 + x4=1 generator, δ_class, saturation,
Coleman true-Ann, Lean/LTS wiring all still owed.
`closes=0` until a leaf actually closes.

RESULT swarm110_t17_v4_predispatch_fixes fix1=provenance_script_v4+witFlag_conditional_on_isoUsed+header_DEBUG_names fix2=driver_accept()_RESULT+JSON+verifier_gates+selftest_mutations repin=exporter_first_sha256_EXPORTER_PIN_split41_23_verifier_pin_unchanged preflight=grep_v3_history_only+check+selftests+print dispatch=after_bundle_ref_R1H2 isoUsed=2 kerDimUpper=7 GRH=1 delta_paid=0 closes=0 EXIT:0

## Friction footer

- Slowed by: the two §5 fixes look one-line each but aren't —
  flags text is one Str argument among many (conditional
  wording needs a precomputed `witFlag`, and THEORY-BRIDGE
  tokens must survive), and driver acceptance spans three
  artefacts (RESULT/JSON/verifier) whose field sets only
  partially overlap (exactTests RESULT-only, provenance
  JSON-only), so the gate had to be factored pure to be
  mutation-testable without a slot.
- Guessed: nothing numeric. Judgement calls flagged inline:
  exactRows gate ≥1 not ==2, sigma_rank ungated, exactTests
  gated at cap 120 not budget 63 — each follows swarm110
  §2/§6 reasoning but is this sheet's encoding of it.
- Rule that would help: provenance/acceptance fixes ship as
  exact-edit sheets (old text → new text + repin order +
  grep acceptance test) whenever the applying lane may
  differ from the specifying lane; "fix the label" briefs
  otherwise re-derive line numbers and pin order each time.
