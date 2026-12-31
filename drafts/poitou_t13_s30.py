#!/usr/bin/env python3
import sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parent))
from run_poitou_d2_shard import run_shard
run_shard(t=13, shard=30, lo=4758866677, hi=4922933343, B0=5087000000, L=22.35, p_base=0, max_retry=64)
