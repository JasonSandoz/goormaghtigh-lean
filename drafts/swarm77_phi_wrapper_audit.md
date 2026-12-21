# swarm77 5/10 — phi wrapper audit (2026-12-21)

Scope ONLY this file. NO Lean/git/heavy CAS run. Light checks only:
`py_compile` OK, `--help`, `--dry-run` (no Lean, no log created),
`sha256sum`/`wc` on pinned bytes.
Audit: `drafts/phi_t10_check_wrapper.py` (14592 B) vs
`drafts/phi_split_resume_card.md` (swarm73 8/10).

## Verdict

**Compliant for a main-agent serialized launch, with procedural
(not code-enforced) residues below. Do not launch now:** dry-run
2026-12-21T16:27:34Z `avail_kb=246848` (balloon_kb=6443824) <<
`reqFree_kb=2097152`, `memGate=FAIL` — correct outcome is defer.
No resume log exists yet (`check_*phi_t10_split_resume*` absent);
zero φ claim moves from this audit.

## Evidence table

| Card requirement | Wrapper | Verdict |
|---|---|---|
| Mem gate ≥2 GiB=2097152 kB, re-read `/proc/meminfo` launch minute, computed `memGate=`, FAIL=defer, no silent lowering (§1.1,§2) | `REQ_FREE_KB=2097152` const, no CLI override; `build_header()` reads meminfo after lock+log-open, immediately pre-run; header `avail_kb/swapFree_kb/balloon_kb/reqFree_kb/memGate=`; FAIL → DEFER line, code 3, no Lean | PASS. Dry-run correctly FAIL at 246848 kB |
| Serialized, main only, swarm/heavy CAS quiesced, one Lean (§1.2) | Requires `--main-serialized` attestation (else EXIT:2, no log); non-blocking exclusive `flock` on `drafts/.phi_t10_check.lock` (held → EXIT:5) | PARTIAL — see G1 |
| Sha pin `e98d6cac…da053`, 22781 B/644 lines, drift=stop, no hand-edit/re-pin (§1.3) | Full sha+bytes+lines pinned as consts, hashed live, `shaPin=PASS/FAIL` in header; drift → STOP, code 4, no Lean. Independently verified: sha256 `e98d6cacc17c4861dc8fc97a39ac1d8c35e1a4db3c210a21dfa0d8224bfda053`, 644/22781 | PASS |
| Lean path `~/.elan/bin/lean` executable, echoed (§1.4) | `Path.home()/.elan/bin/lean`, `is_file+X_OK`, `lean_path=/lean_executable=/lean_argv=` logged; missing → code 127. Dry-run: `/home/hatch/.elan/bin/lean`, yes | PASS |
| New log, never overwrite, resume<N> (§1.5) | `O_CREAT\|O_EXCL` open; default first-absent `check_<UTCdate>_phi_t10_split_resume<N>.log`; existing `--log` refused EXIT:2. Interrupted/monolith logs untouchable by construction | PASS (G4 caveat) |
| Cap600 pre-registered, no extension; peak RSS via `RUSAGE_CHILDREN.ru_maxrss`, no `/usr/bin/time`; no bare `h2_check.sh` (§2) | `CAP_S=600` const, no override; `communicate(timeout=600)` → killpg SIGKILL → 124; footer `peak_rss_kb=`+semantics line; `h2_check.sh`/`/usr/bin/time` appear only in docstring warnings (grep-verified) | PASS |
| Header computed; footer `wall_s=/peak_rss_kb=/EXIT:<n>` mandatory; missing EXIT = interrupted (§2) | All card header fields present (+target/sha_pinned/bytes/lines/executor/shape); footer in `finally`, each line flush+fsync; exceptions → `wrapper_exception=` + EXIT:2; signal death keeps negative code (EXIT:-9), timeout EXIT:124 | PASS (G2,G3) |
| Lean shape `-j1 -s65536`, import-free, no LEAN_PATH (§2) | Exact argv, `cwd=repo`, target const `drafts/h2_phi_t10_bridge.lean`; no target/cap/gate CLI args exist | PASS |
| No monolith retry / same-shape retry / cap raise after -9/124; localisation instead (§4) | One run per invocation, no retry loop, pinned split bytes only; -9/124 logs localisation note; EXIT:0 logs axioms→M1–M6→docs note (§3 order) | PARTIAL — see G5 |
| Axioms then mutations after EXIT:0 (§3) | Not implemented (correctly out of wrapper scope); only header `mutations_pre_registered=` (sane default) + EXIT:0 reminder note | PASS as reminder; main must still execute §3 |

## Gaps / risks (none launch-blocking if main honours card)

- **G1 Serialized is attestation + self-lock only.** Flock excludes
  a second copy of *this* wrapper, not `h2_check.sh`, a bare lean,
  CAS, or swarm. Quiescence remains caller's word, as docstring
  honestly states. Acceptable per card (main-only executor), but
  never cite the lock as proof of a quiesced slot.
- **G2 EXIT logging has pre-log exits.** Refusals before log-open
  (no flag EXIT:2, lock held EXIT:5, log-exists EXIT:2) print EXIT
  to stdout only, no log — correct (no-overwrite), but a stdout
  capture is not a check log. Likewise `--dry-run` prints `EXIT:0`
  even when `memGate=FAIL` (observed); it is labelled
  `dry_run=yes lean_run=no`, yet a grepped `EXIT:0` from dry-run
  output must never be cited as a pass. Footer EXIT is the *last*
  EXIT line; child output is logged verbatim before it.
- **G3 Killed wrapper = no footer (by necessity).** SIGINT/SIGTERM
  are forwarded to the child group and footer still written; but
  SIGKILL/OOM of the wrapper itself leaves START-without-EXIT =
  interrupted/not-checked, exactly card semantics. Also child
  output is buffered (`communicate`), not streamed despite the
  `run_lean` docstring — a killed run loses Lean's partial output,
  weakening §4 localisation (wall/peak/header survive via fsync).
  Minor docstring fix: "buffer", not "stream".
- **G4 `--log` / `--mutations-pre-registered` are verbatim.**
  `--log` can break the resume<N> naming discipline (still O_EXCL);
  a newline in `--mutations-pre-registered` (or log path) would
  inject forged header lines, potentially a fake `EXIT:0`. Main is
  trusted, so low risk; cheapest hardening: reject `\n`/`\r` in
  both args and require `--log` basename match the resume pattern.
  Not done here (scope = audit file only).
- **G5 Cross-invocation retry not prevented.** Nothing stops main
  re-invoking after EXIT:-9/124, producing resume2 same-shape —
  card §4 forbids it, wrapper only notes it. One-attempt-per-window
  and localisation-before-retry stay procedural. If enforced in
  code later: refuse when a prior resume log ends EXIT:-9/124
  without a localisation note — but that is a new pre-registered
  change, not a silent patch at launch minute.
- **G6 Small inconsistencies.** Process exit code for signal death
  is `128+|code|` (e.g. 137) while log says `EXIT:-9` and docstring
  says "child's code" — log is authoritative, docstring should say
  so. Gate is checked before sha/lean, so a FAIL-gate deferral
  masks a simultaneous drift in the *code* (header still shows
  `shaPin=`). Log date is UTC, card examples are run-date —
  harmless if actual name read from `log=` header line.
  `peak_rss_kb` on defer/stop paths (no child) reads 0 — not a
  measured peak, must not reprice the gate.

## Recommended launch sequence (main, when gate passes)

1. Quiesce swarm/CAS; `--dry-run` sanity (gate/sha/lean) — but
   gate must re-pass inside the real invocation, dry-run PASS
   authorises nothing.
2. `python3 drafts/phi_t10_check_wrapper.py --main-serialized`
   (default log name, default mutations string unless M6 log path
   is pinned verbatim without newlines).
3. Cite result only as log name + sha + footer EXIT; EXIT:0 →
   card §3 axioms, then M1–M6, then docs fold; -9/124 → §4
   localisation package, no same-shape retry.

## Friction footer

- Trouble: dry-run prints `EXIT:0` beside `memGate=FAIL` — the
  exact grep-for-EXIT misread the card's friction footer warns
  about, now in wrapper clothing. Rule: cite φ results only from
  an O_EXCL resume log's footer EXIT + sha; dry-run/refusal stdout
  EXIT lines are not evidence. Measure: φ claims citing log+sha+
  footer EXIT = 100%.
- Trouble: "serialized" in the wrapper name/flag over-reads as
  enforcement; flock covers only itself. Rule: audit tables split
  code-enforced vs attestation for every gate (mem/sha/cap/log =
  code; quiescence/retry/axioms-order = procedural).
- Guessed: nothing material — gate/sha/lean values are from the
  live dry-run above; G4 newline injection is code-read, not
  exercised (exercising it would create a log, out of scope).
  `py_compile` created `drafts/__pycache__/` as a side effect;
  harmless, not cleaned (scope).
