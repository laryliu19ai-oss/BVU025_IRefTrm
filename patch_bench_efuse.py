#!/usr/bin/env python3
# Patch bench_BVU025_CoSim_BASE_TM14_DigiM.v:
# Fix eFUSE hierarchical path: missing layer eFuse1024bits_TopLV3_A01_0
#
# Wrong: TOP.FUSE.efuse_model_top_0.ini_mem
# Right: TOP.FUSE.eFuse1024bits_TopLV3_A01_0.efuse_model_top_0.ini_mem

import re

fname = 'bench_BVU025_CoSim_BASE_TM14_DigiM.v'

with open(fname, 'r') as f:
    content = f.read()

# Old path (missing one hierarchy level)
old_path = 'TOP.FUSE.efuse_model_top_0'
# Correct path (matching efuse_model.sv structure)
new_path = 'TOP.FUSE.eFuse1024bits_TopLV3_A01_0.efuse_model_top_0'

count = content.count(old_path)
if count > 0:
    content = content.replace(old_path, new_path)
    print(f'[OK] Replaced {count} occurrences of eFUSE path')
    print(f'  Old: {old_path}')
    print(f'  New: {new_path}')
else:
    if new_path in content:
        print('[SKIP] Path already updated')
    else:
        print('[ERR] Pattern not found')

with open(fname, 'w', newline='') as f:
    f.write(content)

print('[DONE] File written')

# Verify
with open(fname, 'r') as f:
    verify = f.read()
remaining_old = verify.count(old_path)
new_count = verify.count(new_path)
print(f'\n=== Verification ===')
print(f'Old path remaining : {remaining_old}')
print(f'New path occurrences: {new_count}')
