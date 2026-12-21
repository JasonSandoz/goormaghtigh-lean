# swarm77 4/10 — smallt t=3 probe static audit (cap300 + gate B launch card)

Date: 2026-12-21. NO Lean/git/heavy CAS; gp/sage NOT run by author.
Scope: ONLY this file. Audited: `drafts/smallt_t3_probe_ready.gp` (66 lines)
against `drafts/smallt_t3_probe_script.md` (spec) + `drafts/smallt_t3_exact.md`
§1–§2 step 1 (routing/acceptance).
Artefacts ls-verified at audit: probe log
`drafts/pari_20261219_t3_field_probe1.log` ABSENT (correct — it is the next
artefact); certify `drafts/pari_20261219_t3_certify_toy2.log` PRESENT
(cite toy2, never toy1; do not rerun certify).

## Verdict

READY TO LAUNCH under gate B+D cap300, with ONE main-agent decision first
(parisize vs gate floor, §3.1 — inherited verbatim from spec, not introduced
by the .gp). Everything else is a faithful superset of the spec: every
spec statement is present, additions only add heartbeats and machine-checkable
RESULT fields. H2/t3 remain open; this probe closes nothing by itself.

## 1. Spec summary

- G1 field probe, deg-5 field `g=x^5+4(x^4+x^3+x^2+x+1)`: nfinit disc/zk,
  idealprimedec at p=2,3,23 with [e,f] lists, bnfinit(g,1) clgp/fu.
- Acceptance (all required before G2 Selmer): RESULT + EXIT:0;
  disc=1430784=2^8·3^5·23; zk={1,z,z²,z³/2,z⁴/2} up to basis change;
  clgp order 1, fu count 2 matching u1=−3−z, u2=(−2−4z−4z²−z³)/2 up to
  *recorded* unit equivalence; n2=1 (G2 amb=3+n2+n3+n23 = 4+n3+n23 iff n2=1;
  targets=[2,n3−1,n23−1]; amb/targets ONLY from this log).
- Kill: hK>1 / disc or basis mismatch / n2≠1 → stop, re-examine ambient +
  rank-1 claim, never exporter on guessed amb/targets. EXIT:124 = record,
  never extend cap. Missing RESULT = failure even on EXIT:0.
- PASS → G2 fast Selmer cap900; expected FAIL_ker_above_threshold, kerDim=1,
  slack=−1 pre-registered. No Exact-3/Stoll at t3. bnfinit GRH-rigorous
  until certify; certify=1 already in toy2, merged in-export at schema-v2.

## 2. Line-by-line gp audit (lines 48–66; 1–47 header)

| Line(s) | Check | Result |
|---|---|---|
| 48 `default(parisize,2000000000);` | spec-verbatim; ~1907 MiB vs gate floor 1024 MiB | ⚠ §3.1 |
| 49 START + `version()` | gp version in log for citation | ✓ |
| 50/53/61/63 HEARTBEAT + `gettime()` | addition vs spec; brackets nfinit/bnfinit, so a cap300 expiry localises the hanging stage | ✓ improvement |
| 51 `g=x^5+4*sum(i=0,4,x^i);` | = x⁵+4x⁴+4x³+4x²+4x+4, deg 2t−1=5 ✓; fresh `gp -q`, no stale `x` | ✓ |
| 52/54 `nf=nfinit(g); print disc, zk` | spec-verbatim; `nf.disc`/`nf.zk` standard members | ✓ |
| 55–60 dec2/dec3/dec23 unrolled | spec used a `for(i=1,3,my(...))` loop; unrolled form is semantically identical, prints same `dec p= n= ef=` lines, removes loop/`my` failure modes, and keeps #dec2/#dec3/#dec23 in scope for RESULT | ✓ (deviation, §3.2) |
| 62 `bnf=bnfinit(g,1);` | spec-verbatim (recomputes from g, not nf — mandated; seconds-scale, basis/unit identity is what probe owes) | ✓ |
| 64 `clgp=, fu=` verbatim | fu printed in full for recorded-equivalence check, not eyeballed | ✓ |
| 65 RESULT | superset of spec `RESULT t3_field_probe disc=`: adds `disc_ok=(nf.disc==1430784)`, `clgp_order=bnf.clgp[1]`, `fu_count=#bnf.fu`, `n2/n3/n23`, `gp=version()` — acceptance 1/2/4/5 machine-readable from one line | ✓ improvement |
| 66 `quit;` | last statement; top-level only, no multi-line defs, all statements `;`-terminated | ✓ |
| (absent) error trapping | correct: any GP error ⇒ no RESULT ⇒ failure by rule, even on EXIT:0 | ✓ |

Arithmetic rechecked statically (python3, no CAS):
2⁸·3⁵·23 = 1430784 ✓. Gate thresholds in header awk: 1024 MiB = 1048576 KiB,
512 MiB = 524288 KiB — `/proc/meminfo` units are KiB, awk constants correct ✓.
Header acceptance/kill/pass text matches spec §2–§3 and exact §2 step 1–2
verbatim in substance ✓.

## 3. Discrepancies / risks

1. **parisize vs gate B floor (main decision, pre-launch).** parisize
   2,000,000,000 B ≈ 1907 MiB, but gate B+D only requires MemAvailable
   ≥1024 MiB. If PARI commits the parisize stack at startup, a launch at
   1024–1907 MiB available can OOM/swap-thrash a deg-5 job that needs
   almost nothing (certify total_ms=24). Inherited from spec §1 verbatim —
   spec and gate were written against different floors. Options for main:
   (a) launch only when MemAvailable ≥ ~2.5 GiB (gate reading recorded), or
   (b) record a one-line deviation lowering parisize (e.g. 256000000) in
   the launch note before running — deg-5 nfinit/bnfinit will not notice.
   Either is fine; launching at exactly the 1024 MiB floor with 2 GB
   parisize is the only bad combination. Do not silently edit the .gp
   without recording which option was taken.
2. **"Verbatim core" claim is not literal.** Header says source is spec §1
   verbatim core; dec loop is unrolled and HEARTBEAT/RESULT fields added.
   All changes are safe-direction (more logging, fewer constructs), but
   the header should not be cited as byte-verbatim. This audit is the
   record of the delta; no .gp edit needed.
3. **Gate reading not persisted.** Header launch block greps /proc/meminfo
   to stdout and echoes EXIT to stdout; neither lands in the probe log.
   Spec requires gate "logged at launch minute". Fix at launch (card §4):
   append gate lines + EXIT to the log or the live status sheet same minute.
4. **zk / fu equivalence still manual.** RESULT asserts disc/clgp_order/
   fu_count/n2, but zk basis-change and fu unit equivalence (acceptance
   3–4) are judgement steps on lines 54/64. Whoever accepts must write the
   equivalence down (spec §2.4); a bare "looks right" does not pass.
5. Minor: `bnfinit(g,1)` flag and GRH status ride on spec; quote
   "bnfinit default GRH-rigorous, certify=1 in toy2" with any number taken
   from this log until schema-v2 merge. No number from this probe is
   unconditional on its own.

## 4. Gate B launch card (cap300, main agent only)

Preconditions: one heavy CAS at a time, main-held; probe log absent;
§3.1 option (a) or (b) chosen and recorded; cap FROZEN 300s.

```bash
cd ~/workspace/goormaghtigh-lean
LOG=drafts/pari_20261219_t3_field_probe1.log
test ! -e "$LOG" || { echo "ABORT no-overwrite: $LOG exists — read it, never clobber"; exit 1; }
grep -E 'MemAvailable|SwapFree' /proc/meminfo | tee -a "$LOG"   # gate reading persisted (§3.3)
awk '/MemAvailable/{m=$2} /SwapFree/{s=$2} END{exit !(m>=1048576 && s>=524288)}' /proc/meminfo \
  || { echo "ABORT gate B+D: MemAvailable<1024MiB or SwapFree<512MiB (record reading, do not launch)"; exit 1; }
# if §3.1(a): additionally require MemAvailable >= 2621440 KiB (~2.5GiB) before proceeding
PATH=$HOME/miniforge3/envs/sage/bin:$PATH timeout 300 gp -q \
  < drafts/smallt_t3_probe_ready.gp >> "$LOG" 2>&1; echo "EXIT:$?" | tee -a "$LOG"
grep -E 'START|HEARTBEAT|disc=|dec |clgp=|RESULT' "$LOG"
```

Expected: seconds-scale (certify 24ms precedent); START, 4 HEARTBEATs,
disc=/zk, three dec lines, clgp=/fu=, RESULT with disc_ok=1,
clgp_order=1, fu_count=2, n2=1, EXIT:0.

Accept only if ALL: RESULT present + EXIT:0; disc_ok=1; zk matches
{1,z,z²,z³/2,z⁴/2} up to recorded basis change; clgp_order=1, fu_count=2
with recorded unit equivalence to u1/u2; n2=1, n3/n23 transcribed verbatim
for G2 amb=3+n2+n3+n23, targets=[2,n3−1,n23−1].

Abort/record routing: gate below floor → record reading, no launch, no
sheet-stacking (next t3 artefact still the probe log). EXIT:124 → record
as finding (HEARTBEATs localise stage), never extend cap, no rerun without
changed hypothesis. Missing RESULT (any EXIT) → failure, read log for GP
error. hK>1 / disc/basis mismatch / n2≠1 → kill routing §1, no exporter.
PASS → same turn: fold outcome into live status sheet (+STATUS/plan/
OBLIGATIONS if material) quoting log path + gp version; queue G2 cap900.

## Friction footer

- Trouble: spec §1 parisize (2 GB, 2026-12-19 queue sheet) and gate B+D
  floor (1024 MiB, 2026-12-21) were set in different sheets and never
  cross-checked; the ready .gp faithfully inherited both. Rule: any
  ready-to-run CAS file's header must state parisize/stack demand next to
  the gate floor and assert demand ≤ floor (or name the higher launch
  floor). Expected effect: gate check at launch is a comparison already
  done on paper, not discovered by OOM. Measure: next ready .gp header
  contains both numbers; zero launches aborted for stack-vs-gate.
- Trouble: header claimed "verbatim core" while quietly improving the
  script (unrolled dec, heartbeats, richer RESULT) — improvements that
  look like forks on a later diff. Rule: ready files list their deltas
  from source in the header (one line each) instead of claiming verbatim.
  Measure: audit of next ready file needs no delta-hunting.
- Guessed: PARI parisize commit behaviour at startup (not tested — gp not
  run per scope); §3.1 options are safe under either behaviour. Runtime
  seconds-scale extrapolated from certify 24ms, cap300 unchanged.
