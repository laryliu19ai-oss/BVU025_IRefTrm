#!/usr/bin/env python3
# Fix BVU025_DIG_TOP_DigiM.sv: restore module name to BVU025_DIG_TOP
# The functional view's module name MUST match the cell name in Cadence
# Cell: "BVU025_DIG_TOP" in library "_00_BVU025A_TOP_DIG"

fname = 'BVU025_DIG_TOP_DigiM.sv'

with open(fname, 'r') as f:
    content = f.read()

old = 'module BVU025_DIG_TOP_DigiM ('
new = 'module BVU025_DIG_TOP ('

if old in content:
    content = content.replace(old, new, 1)
    print(f'[OK] Module name restored: BVU025_DIG_TOP_DigiM -> BVU025_DIG_TOP')
elif 'module BVU025_DIG_TOP (' in content:
    print('[SKIP] Module name is already BVU025_DIG_TOP')
else:
    print('[ERR] Unexpected module name - please check manually')

with open(fname, 'w', newline='') as f:
    f.write(content)
print('[DONE] File written')

with open(fname, 'r') as f:
    verify = f.read()
print('\n=== Verification ===')
print('module BVU025_DIG_TOP present:', 'module BVU025_DIG_TOP (' in verify)
print('module BVU025_DIG_TOP_DigiM present:', 'module BVU025_DIG_TOP_DigiM (' in verify)
