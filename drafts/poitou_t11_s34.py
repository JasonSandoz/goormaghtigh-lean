#!/usr/bin/env python3
import sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parent))
from run_poitou_d2_shard import run_shard
run_shard(t=11, shard=34, lo=31027179457, hi=31996153814, B0=75600000000, L=25.05, p_base=0, max_retry=64)
