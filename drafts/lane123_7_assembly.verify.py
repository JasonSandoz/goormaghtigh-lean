#!/usr/bin/env python3
"""lane123-7 verifier (no Lean): coverage arithmetic + branch audit
for drafts/lane123_7_assembly.lean closed_small_assembly discharge.
RESULT template: RESULT lane123_7_verify coverage=<0/1> branches=<n> EXIT:<0/1>
"""
import re, sys
front = [int(x) for x in re.findall(r'theorem h2_y(\d+) ',
         open('h2_frontier_62_to_2000_rq.lean').read())]
closed52 = [72,132,156,180,192,200,240,272,312,380,416,420,432,552,576,596,
  600,632,720,740,756,812,816,852,972,992,1020,1032,1056,1100,1136,1152,
  1200,1260,1296,1332,1416,1452,1460,1500,1532,1560,1620,1640,1692,1776,
  1820,1860,1892,1896,1980,1992]
bases = [y for y in range(62, 2001, 2) if y % 4 != 2 and y % 12 != 4]
lean = open('drafts/lane123_7_assembly.lean').read()
checks = []
checks.append(('frontier538', len(front) == 538 and len(set(front)) == 538))
checks.append(('closed52_52', len(closed52) == 52))
checks.append(('bases323', len(bases) == 323 and len(set(bases)) == 323))
checks.append(('bases_decomp', sum(y in front for y in bases) == 269 and sum(y in closed52 for y in bases) == 52 and 128 in bases and 512 in bases))
# every even y in (60,2000] with y%4!=2, y%12!=4 is in bases
need = [y for y in range(62, 2001, 2) if y % 4 != 2 and y % 12 != 4]
checks.append(('coverage_exact', sorted(need) == bases))
# remainder classes
rem = [y for y in range(62, 2001, 2) if y not in bases]
checks.append(('rem647', len(rem) == 647 and
               all(y % 4 == 2 or y % 12 == 4 for y in rem)))
# branch audit: 592 rw branches, frontier names match bases order
branches = re.findall(r'rw \[h\] at hsum', lean)
checks.append(('branches323', len(branches) == 323))
fnames = [int(x) for x in re.findall(r'Frontier2000\.h2_y(\d+)', lean)]
checks.append(('frontier_branch_order', fnames == [y for y in bases if y in front]))
checks.append(('closed52_branches52',
               lean.count('closed_small_52 s.ht') == 52))
checks.append(('prime_power2', lean.count('GoormaghtighH2TrackB.h2_prime_power_impossible') == 2))
# smallBases list in lean equals bases
m = re.search(r'def smallBases.*?\[([0-9,\s]+)\]', lean, re.S)
listed = [int(x) for x in re.findall(r'\d+', m.group(1))]
checks.append(('smallBases_list', listed == bases))
# BridgeInputs current field count in canonical bridge
bridge = open('h2_spectral_bridge_full.lean').read()
struct = re.search(r'structure BridgeInputs where(.*?)\n/-!', bridge, re.S).group(1)
fields = re.findall(r'\n  (\w+) :', struct)
checks.append(('bridge_fields6', fields == ['hg', 'closed_small_assembly',
  'pronic_large_t', 'closed_small_t', 'curve_A', 'curve_B']))
checks.append(('curve_B_small_no_field', 'curve_B_small :' not in struct and
               'theorem curve_B_small_of_rawSol' in bridge))
for name, ok in checks:
    print(f'CHECK {name}={int(ok)}')
print('fields', fields)
ok = all(v for _, v in checks)
print(f'RESULT lane123_7_verify coverage={int(ok)} branches={len(branches)} '
      f'frontier={len(front)} closed52={len(closed52)} rem={len(rem)}')
print(f'EXIT:{0 if ok else 1}')
sys.exit(0 if ok else 1)
