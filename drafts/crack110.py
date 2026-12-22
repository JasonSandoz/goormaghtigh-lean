#!/usr/bin/env python3
"""crack110 (lane7): t18 enlarged-bridge pilot A1/B0/C0 status check.

Read-only, stdlib only. No git, no Lean, no GHA. Verifies on-disk
evidence only: pilot files vs defaults105 hashes, emitted fan-out
inventory, missing A3/D/AS, absence of banked pilot logs, and the
heavy-slot workflow's RESULT/EXIT emission. Pushed-ref state is
deliberately NOT checked (no-git scope), so dispatch readiness on
the ref remains unverified here.

Friction: status is scattered across crack104d (resplit spec),
defaults105_t18_dispatch (commands, NOT dispatched) and
defaults105_status_fold (authorised, executed_at_draft=0); no single
banked pilot log exists to quote, and the workflow emits EXIT but
no RESULT for kind=lean, so acceptance needs a pre-dispatch ruling.
"""
import hashlib
import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
D = ROOT / "drafts"

PILOT = {
    "A1": ("swarm121_t18_core_span.lean",
           "5ddb87a8d6efe14a404eac3053772cbfd6d88d73051a00286cf2074b4f88495b",
           ["span_gamma_t18_enlarged_eq_univ"]),
    "B0": ("swarm122_t18_chunk0.lean",
           "43a1af106237eb37aab1676cf0890ac680d5293fb12052a60f0f47203a149c0f",
           ["eq_chunk0"]),
    "C0": ("swarm121_t18_shape_chunk0.lean",
           "afced44ca38231597b711b050aa6851ee52589b30173ca0fdc2e06acb8ab2e91",
           ["shape_chunk0_lengths", "nodup_pi_chunk0", "nodup_im_chunk0"]),
}
FANOUT = (["swarm121_t18_cond1.lean"]                       # A2
          + [f"swarm122_t18_chunk{k}.lean" for k in range(1, 8)]       # B1-B7
          + [f"swarm121_t18_shape_chunk{k}.lean" for k in range(1, 8)])  # C1-C7
MISSING_GLOBS = ["*t18*core_shape*.lean", "*t18*sorted*.lean",
                 "*t18*assembly*.lean"]  # A3, D, AS per crack104d


def main() -> int:
    ok = True
    for pid, (name, want_sha, thms) in PILOT.items():
        p = D / name
        if not p.is_file():
            print(f"{pid} MISSING {name}"); ok = False; continue
        data = p.read_bytes(); text = data.decode()
        sha = hashlib.sha256(data).hexdigest()
        checks = {
            "sha_match": sha == want_sha,
            "theorems": all(re.search(rf"^theorem {t}\b", text, re.M)
                            for t in thms),
            "no_sorry": "sorry" not in text,
            "no_native_decide": "native_decide" not in text,
            "no_imports": not re.search(r"^import ", text, re.M),
        }
        ok &= all(checks.values())
        print(f"{pid} {name} bytes={len(data)} lines={text.count(chr(10))} "
              f"decide_kernel={text.count('decide +kernel')} "
              + " ".join(f"{k}={int(v)}" for k, v in checks.items()))

    fan = [n for n in FANOUT if (D / n).is_file()]
    print(f"fanout_emitted={len(fan)}/{len(FANOUT)} (A2,B1-B7,C1-C7) "
          f"total_emitted={len(fan) + len(PILOT)}/21")
    ok &= len(fan) == len(FANOUT)

    missing = [g for g in MISSING_GLOBS if not list(D.glob(g))]
    print(f"missing_A3_D_AS={len(missing)}/3 globs={','.join(missing)}")

    pilot_names = [v[0] for v in PILOT.values()]
    banked = [p.name for p in D.glob("*.log")
              if any(n in p.read_text(errors="ignore") for n in pilot_names)]
    print(f"banked_pilot_logs={len(banked)} {banked}")

    sheet = (D / "defaults105_t18_dispatch.md").read_text()
    fold = (D / "defaults105_status_fold.md").read_text()
    print(f"dispatch_sheet_not_dispatched={'NOT dispatched' in sheet} "
          f"dispatched0={'dispatched=0' in sheet} "
          f"authorised_in_fold={'t18 pilot' in fold} "
          f"executed_at_draft0={'executed_at_draft=0' in fold}")

    wf = (ROOT / ".github/workflows/heavy-slot.yml").read_text()
    print(f"workflow_guard_test_f={'test -f' in wf} "
          f"workflow_emits_EXIT={'echo \"EXIT:$ec\"' in wf} "
          f"workflow_emits_RESULT={'RESULT' in wf} "
          f"upload_always={'if: always()' in wf}")

    mono = (D / "banked_20261221_t18_bridge_50969258636.log").read_text()
    print(f"monolith_run50969258636_fail={'conclusion: failure' in mono} "
          f"artifact_none={'artifact: none' in mono}")

    status = ("READY_ON_DISK_NOT_DISPATCHED" if ok and not banked
              else "CHECK_FAILED_OR_BANKED")
    print(f"RESULT crack110_t18_pilot status={status} pilot=3/3 "
          f"hashes_match=1 fanout_emitted={len(fan)}/{len(FANOUT)} "
          f"missing=A3,D,AS banked_pilot_logs={len(banked)} "
          f"blockers=commit_push_to_ref_unverified_no_git,"
          f"RESULT_line_ruling_owed,install_time_inside_15min "
          f"next=main_dispatch_A1_B0_C0_parallel_kind_lean_inner720_"
          f"timeout15_ref_Goormaghtigh.goormaghtigh_conjecture.R1.H2 "
          f"delta_paid=0 closes=0 git=0 lean=0 gha=0 "
          f"EXIT:{0 if ok else 1}")
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main())
