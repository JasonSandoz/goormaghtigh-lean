#!/usr/bin/env python3
import sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parent))
from run_poitou_d2_shard import run_shard
run_shard(t=10, shard=2, lo=44533335, hi=88066668, B0=654000000, L=20.3, p_base=1000000)
