# swarm98 t12 REDUCED recovery PREFLIGHT (light, checklist only)

H2 OPEN, delta_paid=0, GRH retained. Source spec:
`drafts/swarm97_t12_reduced_recovery_spec.md` (§1 recovery, §3
acceptance, §4 stops, §5 banking). This file is the preflight
checklist + manifest template for the executing dispatch. Author
ran NO git/Lean/heavy/GHA dispatch and NO download; only
read-only `ls`/`df`/`free` and one `gh run view` (shard 0).
Nothing here pays delta or de-conditions cond2.

## 1. Observed preflight state (2026-12-21 ~11:00 PST)

- [x] Repo present: `~/workspace/goormaghtigh-lean` (ls-verified);
  spec file present; this preflight file did not previously exist.
- [x] Staging filesystem: home disk `/dev/mapper/rv`, 150G total,
  11G used, **140G avail (7%)** — ample for one bundle at a time
  plus 16 extracted `.gz` (spec §5: if total `.gz` > 50MB, STOP
  for a Jason decision before commit).
- [x] `/tmp` is tmpfs 512M, 477M avail — **forbidden staging**
  (spec §1: the /tmp fill silently truncated 7 bundles last time).
  All staging/extraction paths below are on home disk.
- [x] `drafts/` currently 51M; `drafts/t12_reduced/` does **not**
  exist yet — executing dispatch creates it (plus per-shard
  staging dirs) and verifies it starts empty, no stale bundle.
- [x] Memory tight at preflight: ~517M available of 7997M total.
  Recovery parsing/extraction must stay streaming (`grep | gzip`,
  `sha256sum`, `wc -l`); never whole-file load (spec §1.4–1.5).
- [x] Shard-0 artefact name verified read-only:
  `gh run view 50859032362` → run "heavy-slot", job `slot`
  success (1m6s), **ARTIFACTS: `heavy-slot-log`** (only artefact
  listed), EXIT:0. Matches spec §1.1 `-n heavy-slot-log`.
  Shards 1–15 artefact names were NOT checked here (scope);
  executing dispatch should `gh run view <run>` each shard
  immediately before its download (read-only) to catch a
  missing/expired artefact as a §4 STOP before fetching.

## 2. Executing-dispatch checklist (per spec §1, shard order 0..15)

Preconditions, once:

- [ ] Record `df` headroom on home disk in the manifest header.
- [ ] `mkdir -p drafts/t12_reduced`; confirm empty, no other bundle
  anywhere in the tree staging area.
- [ ] Confirm no concurrent heavy/Lean job competing for memory
  (streaming only, but gzip -9 + parse should not fight a check).

Per shard i, strictly sequential — shard i+1 download does not
start until shard i bundle is deleted and staging verified empty:

- [ ] `gh run view <run>` (read-only): artefact `heavy-slot-log`
  listed; else §4 STOP (missing/expired = Jason/main decision,
  no re-dispatch authorised by the spec).
- [ ] `gh run download <run> -n heavy-slot-log -D drafts/t12_reduced/staging_shard<i>`
  — exactly one bundle on disk at any moment.
- [ ] `staging_shard<i>/slot.log` exists and non-empty; else STOP,
  never score around it.
- [ ] `sha256sum slot.log`: first 12 hex equals the pin in §3;
  record FULL sha256 in manifest. Mismatch = STOP, bundle
  quarantined undeleted, no next shard.
- [ ] Streaming parse: exactly one `RESULT bddf_t12_production_gp`
  line with `shard=<i> lo=<lo> hi=<hi> primes=<P> candidates=<C>
  reduced=<R> skipped=0 ... delta_paid=0 grh=1` matching the §3
  row, and `EXIT:0` present. Identity from these fields, never
  run-id order. Any deviation = STOP.
- [ ] Extract: `grep '^REDUCED p=' slot.log | gzip -9 > drafts/t12_reduced/shard<i:02d>.reduced.txt.gz`;
  `gzip -dc | wc -l` equals R. Record slot.log + .gz byte sizes
  and .gz sha256.
- [ ] Only after all above pass: delete staging bundle, verify
  staging empty. Deletion before verified extraction forbidden.
- [ ] Emit per-shard RESULT (§4) and append manifest row before
  next shard (crash-resumable: manifest row + matching .gz sha
  ⇒ skip on resume, never re-download).

After shard 15, before any conversion:

- [ ] Aggregate pins: Σprimes=148929, Σcandidates=Σreduced=148992,
  Σskipped=0, intervals contiguous covering (0,2000000] once.
  Mismatch = STOP before conversion (wrong/missing/dup log set).
- [ ] Total `.gz` size recorded; >50MB ⇒ Jason decision pre-commit.
- [ ] Conversion (§2 of spec) is a separate priced step: 512-record
  benchmark gate, p=3/mutation self-tests, stats before Lean chunks.

## 3. Manifest template (`drafts/t12_reduced/MANIFEST.md`, to create)

Header: date, executor, staging path, `df` headroom at start,
spec + this preflight filenames, aggregate pins, RESULT lines (§4).

Per-shard rows — pins/runs/intervals prefilled from spec §1;
blank columns filled by executor as each shard lands:

| shard | run | lo | hi | primes | reduced | slot.log sha256[:12] pin | slot.log full sha256 | slot.log bytes | .gz file | .gz sha256 | .gz bytes | extracted lines | RESULT ok | EXIT | bundle deleted |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 0 | 50859032362 | 0 | 125000 | 11730 | 11635 | 846414d28259 | | | shard00.reduced.txt.gz | | | | | | |
| 1 | 50859041304 | 125000 | 250000 | 10310 | 10198 | 258192da581a | | | shard01.reduced.txt.gz | | | | | | |
| 2 | 50859100746 | 250000 | 375000 | 9860 | 9942 | aa025034b7de | | | shard02.reduced.txt.gz | | | | | | |
| 3 | 50859109588 | 375000 | 500000 | 9634 | 9628 | 6f5cb7548f89 | | | shard03.reduced.txt.gz | | | | | | |
| 4 | 50859116416 | 500000 | 625000 | 9448 | 9562 | 4732141230e2 | | | shard04.reduced.txt.gz | | | | | | |
| 5 | 50859123149 | 625000 | 750000 | 9252 | 9364 | 9489a23cf403 | | | shard05.reduced.txt.gz | | | | | | |
| 6 | 50859131135 | 750000 | 875000 | 9210 | 9082 | d34e7d5b6812 | | | shard06.reduced.txt.gz | | | | | | |
| 7 | 50859137698 | 875000 | 1000000 | 9050 | 9077 | f3aacda70b82 | | | shard07.reduced.txt.gz | | | | | | |
| 8 | 50859145843 | 1000000 | 1125000 | 9021 | 8863 | ca5112e9c321 | | | shard08.reduced.txt.gz | | | | | | |
| 9 | 50859153137 | 1125000 | 1250000 | 8950 | 8826 | d29713e65348 | | | shard09.reduced.txt.gz | | | | | | |
| 10 | 50859050440 | 1250000 | 1375000 | 8844 | 8853 | 8d5c2c0a54ca | | | shard10.reduced.txt.gz | | | | | | |
| 11 | 50859057753 | 1375000 | 1500000 | 8842 | 8902 | 6ed0e489d5d3 | | | shard11.reduced.txt.gz | | | | | | |
| 12 | 50859065622 | 1500000 | 1625000 | 8730 | 8860 | 701e2d32f1b8 | | | shard12.reduced.txt.gz | | | | | | |
| 13 | 50859074393 | 1625000 | 1750000 | 8723 | 8665 | 7c18b6316fb2 | | | shard13.reduced.txt.gz | | | | | | |
| 14 | 50859083047 | 1750000 | 1875000 | 8683 | 8784 | 9327bace573f | | | shard14.reduced.txt.gz | | | | | | |
| 15 | 50859092293 | 1875000 | 2000000 | 8642 | 8751 | c1bdd75bf0ae | | | shard15.reduced.txt.gz | | | | | | |

Each row also carries its per-shard RESULT line verbatim (§4).
Banking (spec §5): `.gz` set + MANIFEST.md + conversion_stats.json
committed together; manifest+.gz is thereafter the certificate of
record, replayable with no GHA access. Never sha-only banking,
never truncate alphas or drop shards to fit a size cap.

## 4. Acceptance lines (from spec §3, verbatim shapes)

Per shard:

```
RESULT t12_reduced_recovery shard=<i> run=<run> sha12=<pin> sha_match=1 reduced=<R> extracted=<R> result_ok=1 exit_ok=1 bundle_deleted=1 delta_paid=0 grh=1
EXIT:0
```

Aggregate after shard 15 (conversion line per spec §3 after §2):

```
RESULT t12_reduced_recovery shards=16 records=148992 primes=148929 skipped=0 sha_match=16 manifest=drafts/t12_reduced/MANIFEST.md delta_paid=0 grh=1
EXIT:0
```

Any §4 stop (spec): EXIT nonzero, failing shard/field named in
the RESULT line; a partial aggregate is never quoted as the
148992-record result. One retry only if main names it.

## 5. Preflight verdict

READY to execute recovery as specced: staging disk headroom
140G on home disk, shard-0 artefact `heavy-slot-log` confirmed
present, target dir absent/clean, pins + manifest template above.
Open items are executor-side only: per-shard `gh run view` for
shards 1–15, downloads themselves, and the >50MB `.gz` Jason gate
if triggered. No Jason decision owed to start shard 0.

Friction footer: preflight scope allowed only shard-0 artefact
verification, so shards 1–15 expiry risk is still unmeasured —
a mid-sequence expired artefact would STOP recovery part-way
with a partial manifest (resumable by design, but a wasted
dispatch slot). Smallest fixing rule: executing dispatch runs
read-only `gh run view` for ALL 16 runs first (cheap, no
download) and only then starts shard 0; any missing artefact
surfaces before state is created. Measure: next recovery report
shows 16/16 artefact names confirmed pre-download, or names the
missing run/shard as its §4 STOP with zero bundles fetched.
