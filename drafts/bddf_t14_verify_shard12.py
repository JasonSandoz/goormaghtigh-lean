#!/usr/bin/env python3
"""t14 BDDF verifier, shard12 only (GHA calibration, cap900).
Distinct heavy-slot target: concurrency group
heavy-slot-python-drafts/bddf_t14_verify_shard12.py.
Hardcoded shard/B0/cadence; no args. delta_paid=0 grh=1."""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import bddf_t14_shards as m  # noqa: E402

if __name__ == "__main__":
    m.load_export()
    sys.exit(m.verify_logs(
        [Path("drafts/banked_t14_shard12/slot.log")],
        5000000, progress_every=10))
