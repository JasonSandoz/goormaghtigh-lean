# swarm77 3/10 — t9 paircheck ready-script static audit

Date: 2026-12-21. Scope: this file only. Static audit of
`drafts/t9_paircheck_ready.gp` against `drafts/t9_paircheck_exact.md`.
No Lean/git/heavy CAS; `gp` not run. Coefficient-to-JSON equality was
not re-derived (two-file scope); where the script header claims a
generation-time preflight, that claim is audited as a claim, not
re-verified.

## Verdict

Template-faithful, **not launch-compliant as-is**. The GP body matches
the exact card §3 template and §4 acceptance; the launch discipline
around it differs from the card in three places, each flagged in the
script header but none yet authorised by a recorded main decision:

1. **Cap 600s** (header) vs card §2 cap **300s**, never extended
   in-slot (§5). Header requires main to record the supersession in
   the START header — until then 300s governs.
2. **Gate B+D** (MemAvailable ≥1024 MiB + SwapFree ≥512 MiB) vs the
   paircheck sheets' MemAvailable ≥2 GiB. Card §2: stricter gate
   governs unless main records B+D supersession in the START header.
   Header repeats this correctly; the record does not exist yet.
3. **Artefact path**: card §3 has main write
   `drafts/make_t9_paircheck.py`, run its F2 preflight assertions
   against the pinned JSON, and emit `drafts/t9_paircheck.gp`
   (sha256 recorded, stale-constant grep). Both generator and
   `t9_paircheck.gp` are still absent (checked this slot); the ready
   script is a de facto replacement artefact whose embedded constants
   carry only a header assertion ("F2 preflight asserted at
   generation"). Launching it directly skips the §3 generation gate
   unless main separately supplies the preflight evidence and records
   the script sha256: `9641f5424d4363820669b4bc2a9d04464cb70c29a94069f9be4b43438f068b54`
   (164 lines, 14977 bytes, computed this slot).

With those three records made explicitly in the START header (or the
card's defaults restored), the script is launchable in a serialized
main-held slot. Without them, launching violates the card even though
the script itself looks correct.

## Inputs

- Header pin matches card §1: `drafts/t9_selmer_fast_v3.json` sha256
  `7158fdeed7a26e31b9d76d8a582a68ae8c85eb6c061512a6cd0512bd43521944`,
  abort-on-drift, never adapt constants. State quoted whole
  (s=4=kerDim, cond1=0, kerSigmaDim=1, GRH-conditional, v=(1,0,1,1),
  d0Coords=(1,0,0,1), σ(d0) 1s at j=12,13,17,19, threshold 6,
  slack 2, isoUsed=0) — satisfies the card's quotability rule and the
  §3 header requirement (sha + v/s/cond1/GRH).
- Shapes verified statically: `A` 32×17 = 544 exact rationals,
  `GAM` 19×17 = 323, denominators ∈ {1,2,23,46}, none zero, no floats.
  Every `GAM` row occurs literally in `A`, at distinct 1-based
  indices [1,2,3,4,5,6,7,8,10,11,12,13,14,15,17,18,20,21,29] —
  consistent with `testCoeffs[j] = ambientGeneratorCoeffs[i]`, though
  JSON-order/label equality itself is generation-preflight territory
  (see Verdict 3).
- In-script assertions are thinner than the §3 preflight, by design of
  the template: A/GAM shapes, unique prime above 2 with (e,f)=(17,1),
  α_v/α_d0 nonzero, each Hilbert sign ∈ {+1,−1}, calls=38. No F2
  assertions (rank Σ=3, ker Σ=⟨v⟩, supports) run inside the GP; they
  live or die with the missing generator.
- Body matches §3: g = x^17 + 4·Σ_{i=0}^{16} x^i, `nfinit(g)`,
  `idealprimedec(nf,2)`, α_v = a[1]a[3]a[5]a[6]a[7]a[9]
  (= a0·a2·a4·a5·a6·a8), α_d0 = a[3]a[6]a[7]a[9] (= a2·a5·a6·a8),
  expected d0 pattern −1 exactly at 12,13,17,19, two 19-loops =
  38 raw `nfhilbert` calls (2 call sites; counter asserted).
  Independence grep is clean: `bnfinit|bnfsunit|idealstar|localRows|gram`
  all absent (0 hits; `GAM` does not match lowercase `gram`).

## Caps / launch discipline

- Card: 300s, expiry = EXIT:124 recorded, diagnose, reprice under a
  new sheet; one retry for a diagnosed cause, same cap/pins/gate;
  second VOID = stop (§4). Script header: 600s via
  `/usr/bin/timeout 600 "$HOME/miniforge3/envs/sage/bin/gp" -q`
  (exact paths, never bare `gp` — matches card), expiry VOID, no
  in-slot extension, no rerun at bigger cap, `_retry1` fresh log name,
  second VOID stops. Retry/VOID mechanics match the card; only the
  cap value differs, and its stated authority is the swarm76 brief,
  not a card amendment.
- **No expiry has occurred for this job**: per the card's artefact
  check and this slot's listing, no paircheck log exists and the job
  has never launched (memory-blocked). So 600s is a pre-emptive
  doubling of an unmeasured estimate (card friction footer: cap and
  parisize are adjudication estimates), not a post-expiry reprice
  under the §4 protocol. Main should record it as such, or run 300s
  first and let an actual EXIT:124 price the increase.
- Everything launch-critical (timeout, memory gate, START header,
  test-not-exist, verifier) lives in header comments; the script
  enforces none of it. That matches "main-held", but the wrapper main
  actually runs is the real discipline — it should be saved verbatim
  with the log.

## RESULT / export lines

- Exactly one RESULT print statement; on pass it emits exactly
  `RESULT t9_cond1_paircheck v_all_plus=1 d0_pattern_ok=1 calls=38`
  (integer flags from `(#vbad==0)` / `(#dbad==0)`), preceded by
  `vsigns=`/`dsigns=` with `vbad=`/`dbad=` lists — everything §4
  acceptance greps for. The header comment also contains the RESULT
  string, but comments never reach stdout, so a log grep stays exact.
- On sign failure the script still prints RESULT with a 0 flag and
  `quit`s — EXIT:0 with failure flags. Header states the conjunctive
  acceptance correctly (EXIT:0 alone never suffices; verifier ok=1 /
  VERIFY_EXIT:0 same run; PASS licenses Gate 2 only, no GRH upgrade,
  halving still blocked). The script does not run the verifier;
  main's wrapper must, in the same run.
- Export paths `drafts/pari_20261221_t9_paircheck_ready.log` and
  `drafts/t9_paircheck_ready_verify_20261221.log` are both absent
  (checked this slot), guarded test-not-exist in the header, re-date
  if launched later. Script writes no files (no write/system calls;
  stdout only) — so the guard is only as real as main's redirect:
  a bare `>` after skipping the `test ! -e` would silently truncate.
  Names differ from the card's absent `drafts/pari_t9_paircheck.log`;
  harmless, but the exec record should note the ready-log is the
  Gate-1 artefact so nobody later waits on the card's filename.

## Memory discipline

- `default(parisize, 1000000000)` ≈ 954 MiB, set before `nfinit`.
  The card never states a parisize value (it lives in the sheet
  template), so 1e9 cannot be verified against the card from these
  two files; header's "never shrink parisize to fit" matches §2.
- Gate arithmetic is tight at the B+D floor: MemAvailable 1024 MiB
  against a ~954 MiB parisize leaves ~70 MiB before the process is
  leaning on the 512 MiB SwapFree backstop, and swapping inside
  `nfhilbert` is exactly how a light job eats its cap. Under the
  sheets' 2 GiB gate the same parisize is comfortable. If main
  records B+D supersession, it should do so knowing the floor case
  is parisize-dominated, not headroom-rich.
- No `parisizemax` or other in-script memory bound: discipline rests
  entirely on the external gate + timeout. Coefficient data itself is
  trivial (867 small rationals; A/GAM/a/gam held simultaneously);
  the memory risk is `nfinit`/Hilbert internals, which only the gate
  and cap govern.
- Card's writing-time reading (MemAvailable 388 MiB) blocked launch
  under either gate; this audit took no fresh reading and authorises
  no launch.

## Differing discipline vs prior expiry

The header names two deliberate departures from the prior
300s pricing/expiry discipline, and they pull in opposite directions:

- **Heartbeat/STAGE instrumentation (strict improvement):** STAGE
  lines bracket nfinit, coefficient load, α build, and each loop;
  HEARTBEAT prints after every `nfhilbert` call with j, call count,
  sign, and elapsed ms. A cap expiry now localises the stall to a
  phase/call instead of expiring silently. Residual gaps: heartbeat
  prints *after* each call returns, so a stall inside call j shows
  j−1 as last line (still localising); `nfinit` has only begin/done
  brackets; and the diagnostic value depends on main's redirect
  preserving partial stdout when `timeout` kills GP — the wrapper
  should be chosen/recorded with that in mind.
- **Cap doubling before any expiry (authority gap):** see Caps. The
  prior discipline priced expiry as information (record 124,
  diagnose from heartbeat, reprice). Doubling to 600s pre-launch
  spends that information before collecting it. With heartbeats now
  in place, a 300s first run is *more* informative than it was under
  the silent discipline, which weakens the case for pre-emptive 600s
  unless main has a runtime estimate the card doesn't record.

Net: keep the instrumentation unconditionally; treat the 600s cap and
B+D gate as main decisions to record in the START header (or revert
to card defaults), and close the generator/preflight gap before
launch. Nothing here changes the mathematics or the §4 outcomes:
sign failure withdraws v3 Σ, VOID establishes nothing, PASS licenses
Gate 2 only.

## Friction footer

- Trouble: the ready script is correct-looking but its three
  discipline departures (cap, gate, artefact path) are each
  "main must record" items stacked at the launch minute — the same
  in-slot ambiguity the card's friction footer flagged for the memory
  gate, now tripled. A main launching under time pressure can
  silently inherit all three.
- Guessed: nothing numeric; counts/shapes/sha computed statically
  this slot, `gp` not run, JSON equality not re-derived. GP print
  formatting of the RESULT line and partial-stdout survival under
  `timeout` are read from the source, not observed.
- Rule: a ready-to-run script that departs from its governing card
  should carry a single "SUPERSESSIONS PENDING" block listing every
  departure with the exact START-header line main must paste to
  authorise it; audit checks the block against the card, launch
  checks the pasted lines against the block. Departures not in the
  block are defects, not decisions.
