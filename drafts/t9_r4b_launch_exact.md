# t9 R4b launch — exact card (swarm74 1/7, 2026-12-21)

Main-held only. One heavy CAS at a time. No Lean/git/commit in this slot.
This card runs nothing; it is the exact launch main executes.

## Authorization

Jason 2026-12-21 08:15 PST "Defaults go, remember your rules tho",
adopting `1:R4b 2:defer 3:B+C 4:B+D 5:hold-R3`
(`drafts/defaults_launch.md`). R4b = t9 `MODE=diag`, cap600s.
R4d held until R4b reports; longer t9/C13 reruns NOT authorized.
Timeout = recorded timeout, t9 stays GRH-labelled, cap never
extended/escalated in-slot. Pays no field alone (t9 slack B=2,
cond1/σ repair owed regardless); buys pricing evidence only.

## Differing discipline vs earlier t9 diag expiry (required)

Earlier run `drafts/pari_20261219_t9_diag.log`
(sha256 `82e6bf41…f7d23d`) ALREADY had debug=1 + stage prints:
bnfinit done 347ms, clgp=2, fu=8, asserts pass, then
`PHASE 1 [CLASS GROUP]` testing primes ≤47,685,028, last line
`passing p = 12502027 / 47685028` (26.2% of bound, 818 passing
lines), EXIT:124 at cap600. Stage localisation is therefore
already known — do not sell this slot as discovering it.

What differs this time, and is the whole point of spending it:
1. Mem gate B+D readings logged at launch minute (below).
2. Peak RSS recorded (`/usr/bin/time -v`) — reprices gate B.
3. Heartbeat timestamps in the wrapper log (start/end wall clock).
4. Passing-p rate re-measured under known memory: if it again
   reaches ~12.5M/47.7M in 600s, Phase-1 alone extrapolates
   linearly to ~2,290s, pricing/killing any longer blind run.
   A materially different rate = memory contention was the story.

## Mem gate B+D (launch minute, hard)

Launch ONLY if, measured at the launch minute and logged:
`MemAvailable ≥ 1024 MiB` AND `SwapFree ≥ 512 MiB`.
Below either: do not launch, record readings, wait for a
deflation window. Thresholds never lowered in-slot.
(D = platform RAM ask in parallel, does not block.)
Reading at card-writing (2026-12-21 ~08:17 PST): MemAvailable
425,960 kB (~416 MiB) — BELOW gate; SwapFree 886,116 kB — pass.
So: not launchable at writing; gate re-read decides.

## Exact launch command (main-held, cap600)

Script pinned: `drafts/certify_one.gp`
sha256 `ed07a4fe…49df8` (verify before launch; mismatch = stop).
Fresh log, never overwrite the 2026-12-19 expiry log:

```sh
cd ~/workspace/goormaghtigh-lean
sha256sum drafts/certify_one.gp   # must start ed07a4fe
awk '/MemAvailable|SwapFree/{print}' /proc/meminfo
# GATE B+D: launch only if MemAvailable>=1048576kB and SwapFree>=524288kB
export PATH=$HOME/miniforge3/envs/sage/bin:$PATH
LOG=drafts/pari_20261221_t9_certify_diag2.log
{ echo "gateB avail_kB=$(awk '/MemAvailable/{print $2}' /proc/meminfo) swapFree_kB=$(awk '/SwapFree/{print $2}' /proc/meminfo) memGate=pass(>=1024Mi,>=512Mi) start=$(date -Is)"; } > $LOG
T=9 MODE=diag /usr/bin/time -v timeout 600 gp -q drafts/certify_one.gp >> $LOG 2>&1; echo "EXIT:$? end=$(date -Is)" >> $LOG
grep -E "gateB|START|stage|PHASE|RESULT|EXIT|Maximum resident" $LOG
grep "passing p" $LOG | tail -1; grep -c "passing p" $LOG
sha256sum $LOG
```

Notes: `gp` must resolve to Sage-env GP (2.17.4 in prior log;
START line records actual version — quote that, not this card).
`diag` = full `bnfcertify(bnf)` + `default(debug,1)`, provenance
asserts clgp=2/fu=8 before certify. No toy rung needed: script
unchanged since toy+ladder runs (sha above is the check).

## Acceptance: RESULT + export + verifier (same slot)

Bundle, never a RESULT line alone:
- **RESULT/EXIT:** either `RESULT t9_certify mode=diag cert=<c>
  clgp=2 fu=8 total_ms=<n>` with EXIT:0, or EXIT:124 expiry.
  Missing RESULT on EXIT:0 = failure (GP exits 0 on syntax error).
  ABORT line (clgp/fu mismatch) = finding, report verbatim.
- **Export:** the fresh log itself + its sha256 + gateB line +
  peak RSS (`Maximum resident set size`) + last passing-p line
  and count. No JSON export exists for certify; log is the export.
- **Verifier (main, same slot):** grep bundle above confirms
  START t=9 mode=diag, `stage asserts_pass exp_clgp=2 exp_fu=8`,
  `stage certify_start`, PHASE reached, EXIT line present;
  recompute rate = last passing p / 47,685,028 and Phase-1
  linear extrapolation; compare vs 2026-12-19 (12,502,027, 26.2%).
- **Reading:** cert=1 ⇒ t9 δ_class half paid (full mode: class +
  units), GRH label shrinks for t9 only, cond1 defect untouched.
  Expiry ⇒ t9 stays GRH-conditional, rate/RSS price the next ask;
  no auto-escalation. Fold outcome into STATUS/plan/README/
  OBLIGATIONS/status sheet same turn, labels whole.

## Friction footer

- Trouble: defaults sheet authorised R4b but no exact launch card
  existed, and its "differing discipline" condition was unexamined
  — the prior diag already had stage prints, so a naive rerun
  would have been a blind repeat sold as new evidence.
- Rule: every repeat-of-expiry launch card opens by quoting the
  prior log's last stage line + sha, states what measurably
  differs (gate readings, RSS, rate), and pre-registers the
  extrapolation that makes the repeat pay.
- Expected effect: no capped slot is spent re-learning a known
  stage; repeats buy rate/RSS pricing or are not launched.
