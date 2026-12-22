#!/usr/bin/env python3
"""lane117 single harness: re-score/bank t15 full16 + t16 full32 delta.

One code path (score_slice) for both slices, config-driven. Labels whole:
H2 OPEN, closes=0, delta_paid=0, poitou_owed=1, grh=1. Margin != paid.

What is actually banked in-repo at head b314a9f (checked, not assumed):
  t15: record logs drafts/bddf_t15_shard{0,1,2,3}.log complete (RESULT),
       shard4 partial (4772 records, no RESULT, tail missing),
       shards 5..15 record logs ABSENT (slot.logs in GHA artifacts only,
       lane114_t15.md follow-up). Banked summary: lane114_t15.md table
       (4tail + shards 5..15 paired/W at 4dp) + RESULT line.
  t16: record log drafts/bddf_t16_shard0.log PARTIAL only (15552 of
       16949 records, EXIT:124, no RESULT); shards 1..31 record logs
       ABSENT (/tmp/lane115_t16 and lane116 shard11 scratch deleted;
       witness slot.logs in GHA artifacts only). Banked summary:
       lane116_t16_score32.log per-shard records/W (6dp, all 32) +
       TOTAL32/CONTROL31, lane116_t16_harvest.log shard11 RESULT,
       lane116_t16.md RESULT line.
Therefore a full record-level re-score is IMPOSSIBLE from banked data
for either slice. This harness does not fabricate one. It:
  (1) sha256-manifests every input file it reads;
  (2) re-scores every record actually present, per shard, deduped on
      (p, r mod p), with exact-rational plateau coefficients (Fraction
      Simpson interpolation, see below) evaluated in Decimal prec=40,
      tail-truncated only under a printed rigorous bound <1e-35/record;
  (3) verifies every banked RESULT line present in-repo against the
      frozen tuple (shard/lo/hi/cutoff/A/B_taper/ceiling/index/
      paired=candidates/skipped/delta_paid/grh) and against parsed
      PAIRED/SKIP counts where the record log is present;
  (4) recomputes cumulative W/margin from banked summary entries with
      exact Decimal arithmetic (t15: present-record aggregate for
      shards 0..4partial + banked table 4tail,5..15 = hybrid, labelled
      as such; t16: 32 banked per-shard W entries), checks acceptance
      margin >= +1 at summary level, and prints every discrepancy vs
      banked totals as an exact signed diff (flagged DISCREPANCY if
      beyond the rounding tolerance implied by the banked decimals,
      never smoothed);
  (5) enumerates missing shards/fields and refuses record-level
      acceptance (record_level_accepted=0) for both slices.
Witness exact-verification (alpha integral, |N(alpha)|=p, ...) is NOT
rerun here: it is a banked claim (t15 lane114, t16 GP-exact lane115/116)
whose record fields are exactly what is missing for the absent shards.
Caps frozen, no git, no Lean, no Magma, no R3. Writes nothing itself;
the caller redirects stdout to drafts/lane117_delta_harness.log.
Exit 0 iff present-record integrity holds, no beyond-tolerance
discrepancy, and summary-level acceptance holds for both slices.
Missing record logs alone do not fail the exit: they are the reported
fallback state, and record_level_accepted=0 carries that refusal.
"""
import hashlib
import re
import sys
from decimal import Decimal, getcontext
from fractions import Fraction
from pathlib import Path

getcontext().prec = 40
ROOT = Path(__file__).resolve().parent.parent
DRAFTS = ROOT / "drafts"
TAIL_BOUND = Decimal("1e-35")

CONFIGS = [
    dict(t=15, nshard=16, width=62500, cutoff=1000000, A=58, B=60,
         ceiling=Decimal("48.2885"), W_S=Decimal("6.1000125633"),
         index=49152, banked_records=78490,
         banked_W=Decimal("44.6768"), banked_margin=Decimal("2.4883"),
         summary_files=["lane114_t15.md", "lane116_status.md"],
         summary_kind="t15_table"),
    dict(t=16, nshard=32, width=187500, cutoff=6000000, A=65, B=60,
         ceiling=Decimal("55.9937"), W_S=Decimal("9.1879288114"),
         index=32768, banked_records=412437,
         banked_W=Decimal("49.022508"), banked_margin=Decimal("2.216737"),
         summary_files=["lane116_t16_score32.log",
                        "lane116_t16_harvest.log", "lane116_t16.md",
                        "lane116_status.md"],
         summary_kind="t16_score_log"),
]

PAIRED_RE = re.compile(r"^PAIRED p=(\d+) r=(\d+) e=(\d+) alpha=")
SKIP_RE = re.compile(r"^SKIP p=(\d+) r=(\d+)")
KV_RE = re.compile(r"([A-Za-z_][\w]*)=([^\s]+)")

MANIFEST = {}  # path -> (sha256, bytes, role)


def manifest_add(path, role):
    data = path.read_bytes()
    key = str(path.relative_to(ROOT))
    if key in MANIFEST:  # same file serving both slices: merge roles
        sha, nbytes, old = MANIFEST[key]
        assert sha == hashlib.sha256(data).hexdigest()
        MANIFEST[key] = (sha, nbytes, old + "+" + role)
    else:
        MANIFEST[key] = (hashlib.sha256(data).hexdigest(), len(data), role)
    return data.decode(errors="replace")


# ---- exact plateau f: rational coefficients, Decimal evaluation ----
def _G_frac(t, A, B):
    if t < 0 or t > A + 2 * B:
        return Fraction(0)
    if t < B:
        return t / B
    return Fraction(1) if t <= A + B else (A + 2 * B - t) / B


def _f_frac(x, A, B):
    """f_plateau(x) exactly for rational x (Simpson per piece, as in
    drafts/bddf_plateau.py f_plateau, which is exact for the piecewise
    quadratic integrand)."""
    x = abs(x)
    S = A + 2 * B
    if x >= S:
        return Fraction(0)
    # Coerce every breakpoint to Fraction: mixed int/Fraction midpoints
    # ((a+b)/2 on ints) silently contaminate exact arithmetic with float
    # (caught by the _plateau_polys 5th-point assert on [58,60]).
    pts = sorted({Fraction(0), S - x, Fraction(B), B - x,
                  Fraction(A + B), A + B - x, Fraction(S)})
    pts = [Fraction(p) for p in pts if 0 <= p <= S - x]
    if pts[0] != 0:
        pts.insert(0, Fraction(0))
    if pts[-1] != S - x:
        pts.append(S - x)
    tot = Fraction(0)
    for a, b in zip(pts, pts[1:]):
        if b <= a:
            continue
        m = (a + b) / 2
        tot += (b - a) / 6 * (_G_frac(a, A, B) * _G_frac(a + x, A, B)
                              + 4 * _G_frac(m, A, B) * _G_frac(m + x, A, B)
                              + _G_frac(b, A, B) * _G_frac(b + x, A, B))
    return tot / (A + Fraction(2 * B, 3))


def _plateau_polys(A, B):
    """f is piecewise cubic in x with breakpoints at differences of the
    G breakpoints {0,B,A+B,A+2B}. Derive each cubic's coefficients
    exactly (Fraction Vandermonde solve at 4 interior rational points,
    verified at a 5th point against _f_frac)."""
    bps = [Fraction(0), Fraction(B), Fraction(A + B), Fraction(A + 2 * B)]
    cuts = sorted({abs(u - v) for u in bps for v in bps})
    polys = []
    for lo, hi in zip(cuts, cuts[1:]):
        xs = [lo + (hi - lo) * Fraction(i, 5) for i in (1, 2, 3, 4)]
        ys = [_f_frac(x, A, B) for x in xs]
        # Gaussian elimination, Vandermonde [1 x x^2 x^3]
        mat = [[x ** j for j in range(4)] + [y] for x, y in zip(xs, ys)]
        for col in range(4):
            piv = next(r for r in range(col, 4) if mat[r][col] != 0)
            mat[col], mat[piv] = mat[piv], mat[col]
            d = mat[col][col]
            mat[col] = [v / d for v in mat[col]]
            for r in range(4):
                if r != col and mat[r][col] != 0:
                    f = mat[r][col]
                    mat[r] = [v - f * w for v, w in zip(mat[r], mat[col])]
        coeffs = [mat[i][4] for i in range(4)]
        xt = lo + (hi - lo) * Fraction(9, 10)
        assert sum(c * xt ** j for j, c in enumerate(coeffs)) == \
            _f_frac(xt, A, B), (A, B, lo, hi)
        polys.append((Decimal(lo.numerator) / lo.denominator,
                      Decimal(hi.numerator) / hi.denominator,
                      [Decimal(c.numerator) / c.denominator
                       for c in coeffs]))
    return polys


_POLYS = {}


def f_plateau_dec(x, A, B):
    if x >= A + 2 * B:
        return Decimal(0)
    if (A, B) not in _POLYS:
        _POLYS[(A, B)] = _plateau_polys(A, B)
    for lo, hi, c in _POLYS[(A, B)]:
        if lo <= x < hi or (x == hi and hi == A + 2 * B):
            return ((c[3] * x + c[2]) * x + c[1]) * x + c[0]
    raise AssertionError(f"f_plateau x={x} outside polys A={A} B={B}")


_WCACHE = {}


def weight(p, A, B):
    """sum_m 4 log p/(p^m+1) f(m log p), Decimal prec=40. Terms added
    while m log p < A+2B (support) and the rigorous tail bound
    sum_{j>m} 4 log p/p^j = 4 log p * p^{-(m+1)}/(1-1/p) (f<=1)
    is >= 1e-35; omitted tail per record < 1e-35."""
    key = (p, A, B)
    if key in _WCACHE:
        return _WCACHE[key]
    lp = Decimal(p).ln()
    tot, m = Decimal(0), 1
    while m * lp < A + 2 * B:
        tot += 4 * lp / (Decimal(p) ** m + 1) * f_plateau_dec(m * lp, A, B)
        tail = 4 * lp * Decimal(p) ** (-(m + 1)) / (1 - Decimal(1) / p)
        if tail < TAIL_BOUND:
            break
        m += 1
    _WCACHE[key] = tot
    return tot


# ---- generic RESULT verification ----
def verify_result(kv, cfg, shard=None):
    problems = []
    want = dict(cutoff=str(cfg["cutoff"]), A=str(cfg["A"]),
                B_taper=str(cfg["B"]), ceiling=str(cfg["ceiling"]),
                index=str(cfg["index"]), skipped="0",
                delta_paid="0", grh="1")
    if shard is not None:
        want.update(shard=str(shard), lo=str(cfg["width"] * shard),
                    hi=str(cfg["width"] * (shard + 1)))
    for k, v in want.items():
        if k in kv and kv[k] != v:
            problems.append(f"{k}={kv[k]}!={v}")
    if "paired" in kv and "candidates" in kv and \
            kv["paired"] != kv["candidates"]:
        problems.append(f"paired={kv['paired']}!=candidates="
                        f"{kv['candidates']}")
    return problems


# ---- summary adapters: banked entries -> same recompute path ----
def summary_entries(cfg, texts):
    """Return (entries, extra_checks, per_shard_banked).
    entries: list of (label, records:int, W:Decimal, W_decimals:int).
    Only banked numbers, parsed from the named files; nothing invented.
    For t15 the present-record aggregate entry is prepended by caller
    (hybrid); table entries cover 4tail + shards 5..15 only."""
    entries, extra, per_shard = [], [], {}
    if cfg["summary_kind"] == "t16_score_log":
        text = texts["lane116_t16_score32.log"]
        for line in text.splitlines():
            m = re.match(r"shard=(\d+) records=(\d+) W=([\d.]+)$", line)
            if m:
                k, rec, w = int(m.group(1)), int(m.group(2)), \
                    Decimal(m.group(3))
                entries.append((f"shard{k}", rec, w, 6))
                per_shard[k] = (rec, w)
            elif line.startswith(("TOTAL32", "CONTROL31")):
                extra.append((line.split()[0], dict(KV_RE.findall(line))))
    elif cfg["summary_kind"] == "t15_table":
        text = texts["lane114_t15.md"]
        for line in text.splitlines():
            m = re.match(r"\| (4tail|\d+) \| \(([\d,]+),([\d,]+)\] \|"
                         r"[^|]*\| (\d+) \| ([\d.]+) \|", line)
            if m:
                label, rec, w = m.group(1), int(m.group(4)), \
                    Decimal(m.group(5))
                entries.append((f"shard{label}", rec, w, 4))
                if label != "4tail":
                    per_shard[int(label)] = (rec, w)
                else:
                    per_shard["4tail"] = (rec, w)
        m = re.search(r"RESULT lane114_t15 (.+)", text)
        if m:
            extra.append(("lane114_t15_RESULT",
                          dict(KV_RE.findall(m.group(1)))))
    return entries, extra, per_shard


def score_slice(cfg):
    t = cfg["t"]
    print(f"SLICE t={t} nshard={cfg['nshard']} width={cfg['width']} "
          f"cutoff={cfg['cutoff']} A={cfg['A']} B_taper={cfg['B']} "
          f"ceiling={cfg['ceiling']} W_S={cfg['W_S']} "
          f"index={cfg['index']} banked_records={cfg['banked_records']} "
          f"banked_W={cfg['banked_W']} "
          f"banked_margin={cfg['banked_margin']}")
    texts = {name: manifest_add(DRAFTS / name, f"t{t}_summary")
             for name in cfg["summary_files"]}
    entries, extra, per_shard_banked = summary_entries(cfg, texts)

    seen, dupes = set(), 0
    complete, partial, missing = [], [], []
    present_records, present_W = 0, Decimal(0)
    result_lines_verified, integrity = 0, []
    cum_W = Decimal(0)
    for k in range(cfg["nshard"]):
        path = DRAFTS / f"bddf_t{t}_shard{k}.log"
        banked = per_shard_banked.get(k)
        banked_s = (f"banked_records={banked[0]} banked_W={banked[1]}"
                    if banked else "banked_records=na banked_W=na")
        if not path.exists():
            missing.append(k)
            print(f"SHARD t={t} k={k} status=missing_record_log "
                  f"records_present=0 W_present=0 cum_W_present={cum_W:.6f} "
                  f"result_present=0 exit_line=na {banked_s} "
                  f"missing_fields=PAIRED(p,r,e,alpha),RESULT,EXIT")
            continue
        text = manifest_add(path, f"t{t}_record_log")
        recs, skips, result, exit_line = [], 0, None, "na"
        for line in text.splitlines():
            m = PAIRED_RE.match(line)
            if m:
                recs.append(tuple(int(m.group(i)) for i in (1, 2, 3)))
            elif SKIP_RE.match(line):
                skips += 1
            elif line.startswith(f"RESULT bddf_t{t}_pairing_gp"):
                result = dict(KV_RE.findall(line))
            elif line.startswith("EXIT:"):
                exit_line = line.split()[0]
        shard_W, shard_dupes, bad = Decimal(0), 0, []
        for p, r, e in recs:
            if e != 0:
                bad.append(f"e={e}_p={p}")
            if not cfg["width"] * k < p <= cfg["width"] * (k + 1):
                bad.append(f"p_out_of_range_p={p}")
            if (p, r % p) in seen:
                dupes += 1
                shard_dupes += 1
                continue
            seen.add((p, r % p))
            shard_W += weight(p, cfg["A"], cfg["B"])
        problems = list(bad)
        if result is not None:
            problems += verify_result(result, cfg, shard=k)
            if result.get("paired") != str(len(recs)):
                problems.append(f"RESULT_paired={result.get('paired')}"
                                f"!=parsed={len(recs)}")
            if result.get("skipped") != str(skips):
                problems.append(f"RESULT_skipped={result.get('skipped')}"
                                f"!=parsed={skips}")
            if not problems:
                result_lines_verified += 1
        status = "complete" if result is not None and not problems \
            else "partial"
        (complete if status == "complete" else partial).append(k)
        if problems:
            integrity.append(f"t{t}_shard{k}:" + ",".join(problems[:5]))
        present_records += len(recs) - shard_dupes
        present_W += shard_W
        cum_W += shard_W
        miss_parts = [] if status == "complete" else \
            (["RESULT", "tail_records"] if result is None
             else ["see_problems"])
        if exit_line == "na":
            miss_parts.append("EXIT_line")
        miss = ",".join(miss_parts) or "none"
        print(f"SHARD t={t} k={k} status={status} "
              f"records_present={len(recs)} dupes={shard_dupes} "
              f"skips={skips} W_present={shard_W:.6f} "
              f"cum_W_present={cum_W:.6f} "
              f"result_present={int(result is not None)} "
              f"exit_line={exit_line} {banked_s} "
              f"problems={','.join(problems) or 'none'} "
              f"missing_fields={miss}")

    # Banked RESULT lines outside record logs (t16 shard11 harvest).
    if t == 16:
        for line in texts["lane116_t16_harvest.log"].splitlines():
            if line.startswith("RESULT bddf_t16_pairing_gp"):
                kv = dict(KV_RE.findall(line))
                probs = verify_result(kv, cfg, shard=11)
                ok = not probs and kv.get("paired") == "12842"
                result_lines_verified += int(ok)
                print(f"BANKED_RESULT t=16 shard=11 source="
                      f"lane116_t16_harvest.log verified={int(ok)} "
                      f"problems={','.join(probs) or 'none'} "
                      f"record_log=missing")
        m = re.search(r"RESULT lane116_t16 (.+)",
                      texts["lane116_t16.md"])
        if m:
            kv = dict(KV_RE.findall(m.group(1)))
            checks = [kv.get("candidates") == str(cfg["banked_records"]),
                      kv.get("W_verified32") == str(cfg["banked_W"]),
                      kv.get("margin_incl_allS") ==
                      "+" + str(cfg["banked_margin"]),
                      kv.get("delta_paid") == "0",
                      kv.get("closes") == "0"]
            print(f"BANKED_RESULT t=16 source=lane116_t16.md "
                  f"fields_match_cfg={int(all(checks))} "
                  f"candidates={kv.get('candidates')} "
                  f"W_verified32={kv.get('W_verified32')} "
                  f"margin_incl_allS={kv.get('margin_incl_allS')}")
            if not all(checks):
                integrity.append("t16_sheet_RESULT_mismatch")
    if t == 15:
        for name, kv in extra:
            checks = [kv.get("records_total") ==
                      str(cfg["banked_records"]),
                      kv.get("W") == str(cfg["banked_W"]),
                      kv.get("margin_incl_S") ==
                      "+" + str(cfg["banked_margin"]),
                      kv.get("delta_paid") == "0",
                      kv.get("closes") == "0"]
            print(f"BANKED_RESULT t=15 source={name} "
                  f"fields_match_cfg={int(all(checks))} "
                  f"records_total={kv.get('records_total')} "
                  f"W={kv.get('W')} margin_incl_S={kv.get('margin_incl_S')}")
            if not all(checks):
                integrity.append("t15_sheet_RESULT_mismatch")

    # lane116_status.md cross-check: t15 figures current there; its t16
    # figures are the stale 31/32 snapshot, superseded by lane116_t16.md
    # full-32 -- flagged, not smoothed into the t16 recompute.
    status_text = texts["lane116_status.md"]
    if t == 15:
        ok = "78,490" in status_text and "+2.4883" in status_text
        print(f"STATUS_SHEET t=15 lane116_status full16_78490_and_+2.4883"
              f"_present={int(ok)} stale=0")
    else:
        stale = "31/32" in status_text and "+1.8799" in status_text
        print(f"STATUS_SHEET t=16 lane116_status stale_31of32_+1.8799"
              f"_present={int(stale)} superseded_by=lane116_t16_full32"
              f" used_in_recompute=0")
    # Summary-level recompute (exact Decimal). t15 is hybrid by necessity
    # and labelled so; t16 is pure banked per-shard entries.
    if t == 15:
        recompute_entries = [("present_records_shards0-4partial",
                              present_records, present_W, 40)] + entries
        mode = "hybrid_present_records_plus_banked_table"
    else:
        recompute_entries = entries
        mode = "banked_per_shard_summary_only"
    rec_sum = sum(e[1] for e in recompute_entries)
    W_sum = sum(e[2] for e in recompute_entries)
    margin = W_sum + cfg["W_S"] - cfg["ceiling"]
    # Rounding tolerance: half-ulp of each banked entry + banked total.
    tol = sum(Decimal(5).scaleb(-e[3] - 1) for e in recompute_entries
              if e[3] < 40) + Decimal("0.0000005")
    dW = W_sum - cfg["banked_W"]
    dmargin = margin - cfg["banked_margin"]
    discrep = []
    if abs(dW) > tol:
        discrep.append(f"W_diff={dW:+.6f}_tol={tol}")
    if rec_sum != cfg["banked_records"]:
        discrep.append(f"records_sum={rec_sum}!="
                       f"{cfg['banked_records']}")
    cum = Decimal(0)
    for label, rec, w, _dec in recompute_entries:
        cum += w
        print(f"CUM t={t} entry={label} records={rec} W={w:.6f} "
              f"cum_W={cum:.6f} cum_margin={cum + cfg['W_S'] - cfg['ceiling']:+.6f}")
    print(f"RECOMPUTE t={t} mode={mode} entries={len(recompute_entries)} "
          f"records_sum={rec_sum} W_sum={W_sum:.6f} "
          f"margin={margin:+.6f} banked_W={cfg['banked_W']} "
          f"W_diff_vs_banked={dW:+.6f} "
          f"margin_diff_vs_banked={dmargin:+.6f} rounding_tol={tol} "
          f"discrepancy={'DISCREPANCY:' + ','.join(discrep) if discrep else 'none_beyond_rounding'} "
          f"acceptance_ge_plus1_summary={int(margin >= 1)}")
    for name, kv in extra:
        if name in ("TOTAL32", "CONTROL31"):
            sub = [e for e in entries
                   if name == "TOTAL32" or e[0] != "shard11"]
            sW = sum(e[2] for e in sub)
            srec = sum(e[1] for e in sub)
            # TOTAL32 spells it W_verified_gp=, CONTROL31 spells it W=.
            banked_W = kv.get("W_verified_gp") or kv["W"]
            print(f"CONTROL t={t} {name} records_sum={srec} "
                  f"banked_records={kv.get('records')} W_sum={sW:.6f} "
                  f"banked_W={banked_W} "
                  f"W_diff={sW - Decimal(banked_W):+.6f} "
                  f"margin_recompute={sW + cfg['W_S'] - cfg['ceiling']:+.6f} "
                  f"banked_margin={kv.get('margin_incl_allS')}")
            if srec != int(kv["records"]) or \
                    abs(sW - Decimal(banked_W)) > tol:
                discrep.append(f"{name}_mismatch")
    # Present-record subset consistency vs banked aggregate (t16 shard0
    # partial vs banked full shard0; t15 present vs banked 40.1267).
    if t == 16:
        b = per_shard_banked[0]
        print(f"SUBSET t=16 shard0 records_present={present_records} "
              f"banked_full_records={b[0]} "
              f"records_missing_in_log={b[0] - present_records} "
              f"W_present={present_W:.6f} banked_full_W={b[1]} "
              f"W_gap={b[1] - present_W:.6f} "
              f"subset_consistent={int(present_records < b[0] and present_W < b[1])}")
    else:
        print(f"SUBSET t=15 shards0-4partial records_present="
              f"{present_records} banked_cumulative_records=26876 "
              f"W_present={present_W:.6f} banked_cumulative_W=40.1267 "
              f"W_diff={present_W - Decimal('40.1267'):+.6f}")
        if present_records != 26876 or \
                abs(present_W - Decimal("40.1267")) > Decimal("0.00005"):
            discrep.append("t15_present_aggregate_mismatch")

    record_accepted = int(len(complete) == cfg["nshard"]
                          and margin >= 1 and not discrep)
    summary_accepted = int(margin >= 1 and not discrep
                           and rec_sum == cfg["banked_records"])
    print(f"VERDICT t={t} shards_complete={len(complete)}/{cfg['nshard']} "
          f"complete={','.join(map(str, complete)) or 'none'} "
          f"partial={','.join(map(str, partial)) or 'none'} "
          f"missing_record_logs={','.join(map(str, missing)) or 'none'} "
          f"present_records={present_records} dupes={dupes} "
          f"W_present={present_W:.6f} "
          f"result_lines_verified_in_repo={result_lines_verified} "
          f"record_level_accepted={record_accepted} "
          f"summary_level_accepted={summary_accepted} "
          f"margin_summary={margin:+.6f} delta_paid=0 poitou_owed=1 "
          f"grh=1 closes=0")
    return dict(t=t, complete=complete, partial=partial, missing=missing,
                present_records=present_records, present_W=present_W,
                margin=margin, dW=dW, discrep=discrep,
                integrity=integrity, dupes=dupes,
                record_accepted=record_accepted,
                summary_accepted=summary_accepted,
                result_lines_verified=result_lines_verified)


def main():
    print("lane117_delta_harness verdict_first=H2_open closes=0 "
          "delta_paid=0 margin_ne_paid=1 poitou_owed=1 grh=1 "
          "caps_frozen=1 git=0 lean=0 magma=0 r3=0")
    print(f"arithmetic=Decimal_prec40+Fraction_plateau_coeffs "
          f"tail_bound_per_record<{TAIL_BOUND} "
          f"witness_exact_verify=not_rerun_banked_claim_only")
    # Definition reference for f_plateau semantics (hashed, not imported).
    manifest_add(DRAFTS / "bddf_plateau.py", "plateau_definition_reference")
    manifest_add(Path(__file__), "harness_itself")
    results = [score_slice(cfg) for cfg in CONFIGS]
    for path in sorted(MANIFEST):
        sha, nbytes, role = MANIFEST[path]
        print(f"MANIFEST path={path} sha256={sha} bytes={nbytes} "
              f"role={role}")
    ok = all(r["summary_accepted"] and not r["discrep"]
             and not r["integrity"] and r["dupes"] == 0
             for r in results)
    r15, r16 = results
    print(f"RESULT lane117_delta_harness "
          f"t15_complete={len(r15['complete'])}/16 "
          f"t15_partial={','.join(map(str, r15['partial']))} "
          f"t15_missing_record_logs={','.join(map(str, r15['missing']))} "
          f"t15_present_records={r15['present_records']} "
          f"t15_W_present={r15['present_W']:.6f} "
          f"t15_margin_hybrid={r15['margin']:+.6f} "
          f"t15_W_diff_vs_banked={r15['dW']:+.6f} "
          f"t16_complete={len(r16['complete'])}/32 "
          f"t16_partial={','.join(map(str, r16['partial']))} "
          f"t16_missing_record_logs={','.join(map(str, r16['missing']))} "
          f"t16_present_records={r16['present_records']} "
          f"t16_W_present_partial_shard0={r16['present_W']:.6f} "
          f"t16_margin_summary={r16['margin']:+.6f} "
          f"t16_W_diff_vs_banked={r16['dW']:+.6f} "
          f"record_level_accepted_t15={r15['record_accepted']} "
          f"record_level_accepted_t16={r16['record_accepted']} "
          f"summary_level_accepted_t15={r15['summary_accepted']} "
          f"summary_level_accepted_t16={r16['summary_accepted']} "
          f"acceptance_ge_plus1_summary_both="
          f"{int(r15['summary_accepted'] and r16['summary_accepted'])} "
          f"discrepancies_beyond_rounding="
          f"{sum(len(r['discrep']) for r in results)} "
          f"integrity_problems={sum(len(r['integrity']) for r in results)} "
          f"manifest_files={len(MANIFEST)} "
          f"fallback=banked_RESULT_and_summary_lines_only_for_missing_shards "
          f"delta_paid=0 poitou_owed=1 grh=1 closes=0")
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main())
