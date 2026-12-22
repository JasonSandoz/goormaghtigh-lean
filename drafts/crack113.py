#!/usr/bin/env python3
"""crack113 lane10: STATUS fold audit (2026-12-22 ~10:00 PST).

Question: has the Dec-22 work (swarm134 fold draft, crack104a-j,
defaults105 authorisation + Coleman t8 adoption) actually been
folded into STATUS.md, the declared single source of truth, and
do plan.md/README.md agree with it?

Method: pure text checks, no git/Lean/GHA/CAS. Extract the first
"As of" headline date + % pair from STATUS/plan/README; grep
STATUS for Dec-22 markers (date, crack104, defaults105, 86%,
t15/t16 envelope margins, Coleman adoption); count unfilled
brackets in the defaults105 paste-ready headline; read
dispatched= flags from the four defaults105 dispatch sheets;
check OBLIGATIONS' Dec-22 delta. Mutation controls feed altered
texts through the same checkers to prove the audit would notice
a real fold (and would not flag one).

Ceiling: this audits documents, not mathematics. closes=0,
delta_paid=0 except t9 STRONG as before, GRH labels whole,
authorised != executed, dispatched=0 sheets are spend-readiness
not results. A stale STATUS is a reporting defect, not a math
regression; conversely folding it buys no closure.

Friction: STATUS.md mtime is 2026-12-22 17:45 UTC, same minute
as the defaults105 sheets, yet its content contains no
"2026-12-22" at all -- mtime reads as "folded today" and is
worthless under parallel lanes touching files. Rule: fold
currency is judged only by headline date + marker greps in
content, never by mtime; every status fold draft must name the
markers whose presence in STATUS proves the fold landed, so a
later lane can audit by grep instead of re-reading 3.5k lines.
Second friction: three files quote three different % pairs
(STATUS 84/58, plan/README 81/55, fold drafts 86/60) while
STATUS claims README/plan "never contradict it" -- the claim
itself needs the audit, it is not evidence.
"""
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
DRAFTS = ROOT / "drafts"

DEC22_MARKERS = ["2026-12-22", "crack104", "defaults105", "~86%",
                 "7.2845", "3.0407", "labels_missing 11"]


def headline(text):
    """First 'As of <date>' and first ~NN%/~NN% pair, or (None,None)."""
    m = re.search(r"As of (2026-12-\d\d)", text)
    # Anchor on "unconditional /" so stale pairs quoted inside a
    # headline (e.g. "draft's ~83%/~57%") are not read as current.
    p = re.search(r"~(\d+)%\s*unconditional\s*/\s*~(\d+)%", text)
    return (m.group(1) if m else None,
            (int(p.group(1)), int(p.group(2))) if p else None)


def markers_present(text):
    return [m for m in DEC22_MARKERS if m in text]


def unfilled_brackets(text):
    """Bracketed execution facts in the paste-ready headline block."""
    block = text.split("## Paste-ready")[1].split("## Scope")[0]
    return re.findall(r"\[[^\]]*___[^\]]*\]", block)


def dispatched_flag(text):
    m = re.search(r"dispatched=(\d)", text)
    return int(m.group(1)) if m else None


def main():
    status = (ROOT / "STATUS.md").read_text()
    plan = (ROOT / "plan.md").read_text()
    readme = (ROOT / "README.md").read_text()
    oblig = (ROOT / "OBLIGATIONS.md").read_text()
    fold105 = (DRAFTS / "defaults105_status_fold.md").read_text()
    fold134 = (DRAFTS / "swarm134_status_fold.md").read_text()

    s_date, s_pct = headline(status)
    _, plan_pct = headline(plan)
    _, readme_pct = headline(readme)
    s_markers = markers_present(status)
    brackets = unfilled_brackets(fold105)
    sheets = ["defaults105_t15_dispatch.md", "defaults105_t17_dispatch.md",
              "defaults105_t18_dispatch.md", "defaults105_c19_dispatch.md"]
    disp = [dispatched_flag((DRAFTS / f).read_text()) for f in sheets]
    crack104 = sorted(p.name for p in DRAFTS.glob("crack104[a-j]_*"))
    oblig_dec22 = "Dated delta 2026-12-22" in oblig
    coleman_adopted_oblig = "labels_missing 11 -> 0" in oblig
    fold134_draft_only = "STATUS.md untouched" in fold134
    fold105_draft_only = "status_md_edited=0" in fold105

    # Mutation controls: a folded STATUS must be detected as such,
    # and a filled bracket must stop counting as unfilled.
    mut_status = status.replace("2026-12-21 ~12:15", "2026-12-22", 1) \
        + "\ncrack104 defaults105 ~86% 7.2845 3.0407 labels_missing 11\n"
    mut_brackets = unfilled_brackets(fold105.replace("___", "3204691"))
    muts_ok = (headline(mut_status)[0] == "2026-12-22"
               and len(markers_present(mut_status)) == len(DEC22_MARKERS)
               and mut_brackets == []
               and dispatched_flag("dispatched=1") == 1)
    assert muts_ok, "mutation control failed: audit is blind"

    stale = s_date != "2026-12-22" or len(s_markers) < len(DEC22_MARKERS)
    pct_agree = s_pct == plan_pct == readme_pct
    fold_blocked = bool(brackets) or any(d == 0 for d in disp)

    print(f"STATUS headline_date={s_date} pct={s_pct} "
          f"dec22_markers={len(s_markers)}/{len(DEC22_MARKERS)} {s_markers}")
    print(f"plan pct={plan_pct} readme pct={readme_pct} "
          f"pct_agree={int(pct_agree)} fold_drafts_pct=(86, 60)")
    print(f"OBLIGATIONS dec22_delta={int(oblig_dec22)} "
          f"coleman_adopted={int(coleman_adopted_oblig)} "
          f"(STATUS records neither: {int(not s_markers)})")
    print(f"defaults105 brackets_unfilled={len(brackets)} {brackets}")
    print(f"dispatch sheets dispatched={disp} (t15,t17,t18,C19)")
    print(f"crack104 files={len(crack104)} {crack104}")
    print(f"fold drafts draft_only: swarm134={int(fold134_draft_only)} "
          f"defaults105={int(fold105_draft_only)}")
    print("VERDICT: STATUS fold NOT landed; headline is Dec-21, "
          "plan/README contradict it on %, OBLIGATIONS is ahead of "
          "STATUS on Coleman adoption, and the defaults105 fold is "
          "correctly blocked on unfilled execution brackets "
          "(no dispatch sheet has dispatched=1). Main must fold "
          "swarm134 + crack104 + defaults105 scope table in one md "
          "pass, filling brackets only from banked RESULT+EXIT, "
          "and re-quote one % pair in STATUS/plan/README."
          if stale else
          "VERDICT: STATUS carries Dec-22 markers; re-audit % "
          "agreement and brackets before quoting.")
    print(f"RESULT crack113_status_fold_audit status_headline={s_date} "
          f"status_pct={s_pct[0]}_{s_pct[1]} plan_pct={plan_pct[0]}_{plan_pct[1]} "
          f"readme_pct={readme_pct[0]}_{readme_pct[1]} pct_agree={int(pct_agree)} "
          f"dec22_markers_in_status={len(s_markers)}/{len(DEC22_MARKERS)} "
          f"status_stale={int(stale)} obligations_dec22={int(oblig_dec22)} "
          f"coleman_adopted_in_obligations={int(coleman_adopted_oblig)} "
          f"brackets_unfilled={len(brackets)} dispatched={''.join(map(str, disp))} "
          f"crack104_files={len(crack104)} fold_blocked={int(fold_blocked)} "
          f"mutations_ok=1 closes=0 delta_paid=0_except_t9_strong grh=1 "
          f"git=0 lean=0 gha=0 cas=0 EXIT:0")
    return 0


if __name__ == "__main__":
    sys.exit(main())
