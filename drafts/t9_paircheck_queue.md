# t9 paircheck queue — exact slot (swarm50 9/10)

Date: 2026-12-20. Scope: this file only. No Lean, no git, no CAS
run by author, no generator/enlarged-Γ work, no bridge work;
nothing committed/pushed/submitted. This sheet fixes the exact
launch slot for the raw-`nfhilbert` pair-check owed by
`drafts/t9_cond1_adjudication.md` §4B and specified in
`drafts/t9_paircheck_sheet.md` (swarm23: GP template §3,
preflight §1, interpretation §5 — all inherited verbatim, not
re-derived here). It does not authorise the run: main/Jason do,
in a free CAS slot. Where this sheet and the swarm23 sheet
differ on launch mechanics (dated log name, header line,
verifier log), this sheet governs; the mathematics, template,
and acceptance signs are unchanged.

**State at writing: paircheck NOT run.** No
`drafts/make_t9_paircheck.py`, `drafts/t9_paircheck.gp`,
paircheck log, or verify log exists (checked 2026-12-20).
t9 quotable now, whole: **v3 + GRH-conditional +
ker4/threshold6/slack2 + kerDimUpper=4 + s=4=kerDim +
cond1=0/kerSigmaDim=1 + isoUsed=0 + verifier PASS (0 errors,
2 warnings), raw-nfhilbert pair-check owed.** A cond1 quote
without `s=4=kerDim` (plus `isoUsed=0`, GRH label) in the same
sentence is void on sight. Halving/cond2 stays blocked;
Γ=⟨D0⟩ Stoll blocked at t9; this slot upgrades pairing values
only — never the GRH label, never cond1 to 1, closes no row.

## 0. Slot identity and price

- **One light GP job, main-held, held-to-EXIT +
  held-to-verifier in the same run.** `nfinit(g)` +
  `idealprimedec(nf,2)` + exactly 38 `nfhilbert` calls; no
  `bnfinit`/`bnfsunit`/`idealstar`/local-row search/Gram path
  (independence from the fast path is the point).
- Cap **300s** (`/usr/bin/timeout 300`), adjudication §4B
  estimate, unmeasured. Expiry = record EXIT:124 + diagnose +
  reprice; never silently extend, never rerun at a bigger cap
  on inertia.
- Not heavy CAS, but still **never concurrent with a live
  heavy CAS or Lean check** (RAM contention; parisize 1GB in
  template). Queue position vs heavy slots is main's call;
  priced to fit any gap ≥ cap + verifier (~seconds).
- Memory gate: launch only if `MemAvailable ≥ 2GiB`
  (parisize 1GB + `nfinit` headroom); log the reading in the
  START header. Below gate = defer, do not shrink parisize
  silently. (At writing MemAvailable was ~1.4GiB — gate not
  met then; recheck at launch minute.)

## 1. Pins (abort on any drift; do not adapt silently)

- Input `drafts/t9_selmer_fast_v3.json` sha256
  `7158fdeed7a26e31b9d76d8a582a68ae8c85eb6c061512a6cd0512bd43521944`;
  exporter provenance `drafts/t9_selmer_fast_v3.gp` sha256
  `791a3df193f7d41b98b9e782c42ca9e4cd16716fe676a52c1fb26ae02079f6df`
  (provenance only — paircheck must not reuse its σ code);
  v3 log `drafts/pari_20261220_t9_selmer_v3.log` (RESULT
  `s`-less but `cond1=0 … isoUsed=0`, EXIT:0; quote only with
  s=4 from verify log); verify `drafts/t9_v3_verify.log`
  (PASS 0/2, `sigmaCols=4 kerDim=4 s=4`, VERIFY_EXIT:0).
- Claim forms, exact: t=9, branch A, odd-degree model
  `X^2=f(y)`, field `g = x^17 + 4*sum(i=0,16,x^i)` (deg 17,
  genus 8), S_fin = model bad primes =
  `[2,3,71,131,9311,32939,548201]`, normalisation S-unit
  ambient, D0 counted, torsion not subtracted (JSON
  `normalisation` verbatim). σ at 𝔓₂, prime above 2 unique
  (e,f)=(17,1), `localDim=rankAug=19`, `complete=true`
  (rankAug = test-row completeness, **not** rank Σ=3).
  kerDim=4, threshold=6, slack=2, kerDimUpper=4, isoUsed=0,
  depUsed=0, certifyMode=0/certifyResult=0 (GRH-conditional,
  clgp order 2), kerSigmaDim=1, ker Σ=⟨v⟩, v=(1,0,1,1),
  d0Coords=(1,0,0,1), σ(d0)=sigmaD0≠0 with 1s exactly at
  j=12,13,17,19. α_v=a0·a2·a4·a5·a6·a8,
  α_d0=a2·a5·a6·a8 (0-based ambient labels; GP 1-based
  a[1],a[3],a[5],a[6],a[7],a[9] / a[3],a[6],a[7],a[9]);
  γ_j = `stollSigma.testCoeffs[j]`, labels
  a0,a1,a2,a3,a4,a5,a6,a7,a9,a10,a11,a12,a13,a14,a16,a17,
  a19,a20,a28; coeff order ascending x^0..x^16 (pinned by
  a0=−1, a9=x^9/2; author-rechecked 2026-12-20:
  `sigmaPairingMatrix·kernelBasis=sigmaMatrix`, rank Σ=3,
  Σ·d0Coords=sigmaD0, `localMatrix·kernelBasis=0`,
  testCoeffs entrywise = ambient coeffs at their labels).
- Outputs (absent at writing; re-date if launched later,
  never overwrite, no `--force`): generator
  `drafts/make_t9_paircheck.py`, GP `drafts/t9_paircheck.gp`,
  log `drafts/pari_20261220_t9_paircheck.log`, verify log
  `drafts/t9_paircheck_verify_20261220.log`. The swarm23
  sheet's undated `drafts/pari_t9_paircheck.log` is superseded
  by the dated name here.
- Wrappers `test -x`-checked at writing, recheck in §2:
  `/usr/bin/timeout`, `$HOME/miniforge3/envs/sage/bin/gp`
  (never bare PATH `gp`), `/usr/bin/python3`. `/usr/bin/time`
  does not exist here — do not use it; wall time from the
  shell `date` stamps in §3.

## 2. Preflight (main only, foreground; all must pass, else stop)

```sh
cd ~/workspace/goormaghtigh-lean
test -x /usr/bin/timeout && test -x "$HOME/miniforge3/envs/sage/bin/gp" \
  && test -x /usr/bin/python3 && echo wrappers-ok
sha256sum drafts/t9_selmer_fast_v3.json drafts/t9_selmer_fast_v3.gp
# must read 7158fdee…21944 / 791a3df1…9f6df (full §1), else stop
grep -E '^RESULT t9_selmer .* cond1=0 .* isoUsed=0 .*|^EXIT:0$' \
  drafts/pari_20261220_t9_selmer_v3.log
grep -E 'sigmaCols=4 kerDim=4 s=4|PASS \(0 errors, 2 warnings\)|^VERIFY_EXIT:0$' \
  drafts/t9_v3_verify.log
# all lines required; missing = stop (cond1 unmeasured, staffs nothing)
pgrep -af 'stoll_halving|/bin/gp|lean|lake' || true
# must show no live heavy CAS / Lean check; else wait, do not double-queue
test ! -e drafts/pari_20261220_t9_paircheck.log
test ! -e drafts/t9_paircheck_verify_20261220.log
grep -E 'MemAvailable' /proc/meminfo   # gate: >= 2097152 kB, else defer
```

Generation (same slot, before launch): main creates
`drafts/make_t9_paircheck.py` per swarm23 sheet §1–§2 (stdlib
only; F2 gate asserted in-generator, any failure = stop, no GP
emitted, report JSON corruption, never hand-fix constants),
runs it, records the emitted `drafts/t9_paircheck.gp` sha256,
and stale-constant-greps it:
`grep -nE 'bnfinit|bnfsunit|idealstar|localRows|gram' drafts/t9_paircheck.gp`
must be empty. One amendment to the §3 template, launch
mechanics only: insert immediately before the sign loops
`print("PAIRCHECK t=9 s=4 kerDim=4 cond1=0 GRH=1 isoUsed=0 calls_planned=38");`
so the log itself carries the s=kerDim token (template header
comments do not reach the log). RESULT line unchanged.

## 3. Run (exact command; held to EXIT, trap included)

```sh
cd ~/workspace/goormaghtigh-lean
LOG=drafts/pari_20261220_t9_paircheck.log
{ echo "START $(date -u +%FT%TZ) gp=$HOME/miniforge3/envs/sage/bin/gp cap=300";
  grep -E 'MemAvailable' /proc/meminfo;
  sha256sum drafts/t9_paircheck.gp drafts/t9_selmer_fast_v3.json;
} > "$LOG"
set +e
/usr/bin/timeout 300 "$HOME/miniforge3/envs/sage/bin/gp" -q \
  drafts/t9_paircheck.gp >> "$LOG" 2>&1
echo "EXIT:$?" >> "$LOG"; echo "END $(date -u +%FT%TZ)" >> "$LOG"
grep -E '^PAIRCHECK |^vsigns=|^dsigns=|^RESULT |^EXIT:' "$LOG"
```

GP traps, pre-registered: GP can exit 0 on `error()`/parse
failure — EXIT:0 alone is never acceptance; missing/altered
RESULT = failure regardless of EXIT. Template ends `quit;`;
top-level script, no function-wrap needed. Do not end the
launching run, hand off, or spawn-and-close around a live job:
the run stays open until the log carries EXIT plus RESULT or
an explicit failure, **and** §4 verifier lands in the same run
(or a named verifier deferral is logged — not expected at
this size).

## 4. Verifier (same run; PASS with no saved log = unverified)

```sh
cd ~/workspace/goormaghtigh-lean
/usr/bin/python3 - <<'PY' > drafts/t9_paircheck_verify_20261220.log 2>&1
import hashlib, re, sys
log = open('drafts/pari_20261220_t9_paircheck.log').read()
ok = True
def chk(name, cond):
    global ok; ok = ok and bool(cond); print(name, int(bool(cond)))
chk('json_sha', hashlib.sha256(open('drafts/t9_selmer_fast_v3.json','rb').read()).hexdigest()
    == '7158fdeed7a26e31b9d76d8a582a68ae8c85eb6c061512a6cd0512bd43521944')
chk('header_s', 'PAIRCHECK t=9 s=4 kerDim=4 cond1=0 GRH=1 isoUsed=0' in log)
chk('result', 'RESULT t9_cond1_paircheck v_all_plus=1 d0_pattern_ok=1 calls=38' in log)
chk('exit0', re.search(r'^EXIT:0$', log, re.M) is not None)
v = re.search(r'^vsigns=\[([^\]]*)\] vbad=\[([^\]]*)\]', log, re.M)
d = re.search(r'^dsigns=\[([^\]]*)\] dbad=\[([^\]]*)\]', log, re.M)
chk('vsigns_all_plus', v and [int(x) for x in v.group(1).split(',')] == [1]*19
    and v.group(2).strip() == '')
exp = [1]*19
for j in (12,13,17,19): exp[j-1] = -1
chk('dsigns_pattern', d and [int(x) for x in d.group(1).split(',')] == exp
    and d.group(2).strip() == '')
print('RESULT t9_paircheck_verifier ok=%d' % ok)
print('VERIFY_EXIT:%d' % (0 if ok else 1)); sys.exit(0 if ok else 1)
PY
echo "verifier shell EXIT:$?"; cat drafts/t9_paircheck_verify_20261220.log
```

Acceptance is conjunctive: preflight all-pass + generator F2
gate pass + log RESULT exactly
`RESULT t9_cond1_paircheck v_all_plus=1 d0_pattern_ok=1 calls=38`
+ EXIT:0 + vsigns all +1 / dsigns −1 exactly at 12,13,17,19
in-log + verifier `ok=1`/`VERIFY_EXIT:0` in its saved log.
RESULT flags alone are not the certificate.

## 5. Outcome table (pre-registered; no silent rerun)

- **PASS (all §4):** quote t9 as v3 + GRH-conditional +
  ker4/threshold6/slack2 + kerDimUpper=4 + s=4=kerDim +
  cond1=0/kerSigmaDim=1 + isoUsed=0 + **paircheck PASS
  (raw-Hilbert pairing values for v and d0)**. Cond1=0 then
  genuine modulo GRH ambient + B2a identification of σ
  itself. Halving/cond2 still blocked; enlarged-Γ/Coleman
  routes unchanged; GRH label never upgraded. Main folds the
  PASS into STATUS/OBLIGATIONS same turn (pair-check owed →
  discharged, log paths exact).
- **FAIL signs (`vbad` nonempty, or `dbad` nonempty with
  vbad empty):** Gram/coordinate (resp. d0/Gram) bug; v3 Σ
  withdrawn; no t9 σ claim either way until σ stage rerun via
  legacy `sigStage` nfhilbert path (new queue sheet, main
  reprices). Do not cherry-pick the v half, do not rerun
  paircheck hoping for different signs — signs are exact.
- **VOID (EXIT:124, no RESULT, GP error, process death,
  preflight/generator abort):** establishes nothing either
  way; cond1=0 remains quotable only at v3-export strength
  (GRH+B2a labels travelling). One retry allowed only for a
  diagnosed VOID cause, under a new log name
  (`drafts/pari_20261220_t9_paircheck_retry1.log`, verify log
  likewise), same cap/pins; second VOID = stop and reprice
  with main, never a third launch on inertia.
- **Pin drift at preflight:** stop; sheet is stale, main
  re-pins or supersedes. Never edit constants in the GP to
  match a drifted JSON.

## Friction footer

- Slowed: swarm23 sheet already specified the job, so this
  slot had to add only launch mechanics without creating a
  second wording home for the mathematics — template/signs/
  interpretation inherited by reference, deltas (dated log,
  PAIRCHECK header line, verifier) named explicitly.
- Guessed: 300s cap, 1GB parisize, 2GiB MemAvailable gate —
  all unmeasured (adjudication estimate; gate sized off
  parisize, and current ~1.4GiB reading shows it can bite).
  Nothing numeric about σ guessed: pins, supports, sign
  positions recomputed from the pinned JSON at writing.
- Rule that would help: every queue sheet states its
  MemAvailable gate numerically next to parisize and pins a
  verifier command + saved verify-log path in the same sheet
  (held-to-verifier), so light jobs do not inherit heavy-CAS
  folklore or land as EXIT-only claims; measure: next light
  slot launches without a mechanics addendum.
