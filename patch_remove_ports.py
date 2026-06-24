#!/usr/bin/env python3
# Remove spurious port declarations from BVU025_DIG_TOP_DigiM.sv
# Remove: NvRSV9Fh [7:0], NvRSVUSER [7:0], rgMGNopt

fname = 'BVU025_DIG_TOP_DigiM.sv'

with open(fname, 'r') as f:
    lines = f.readlines()

# Lines to remove (exact line content to match)
remove_patterns = [
    '\toutput\twire\t[7:0] \tNvRSV9Fh           ,\n',
    '\toutput\twire\t[7:0] \tNvRSVUSER          ,\n',
    '\toutput\twire\t\trgMGNopt           ,\n',
    '\t.NvRSV9Fh\t    ( NvRSV9Fh\t         ) , \n',
    '\t.NvRSVUSER\t    ( NvRSVUSER\t         ) ,\n',
    '\t.EFUSE_MRGN_OPT\t    ( rgMGNopt\t\t ) ,\n',
]

removed = []
new_lines = []
for line in lines:
    if line in remove_patterns:
        removed.append(line.rstrip())
    else:
        new_lines.append(line)

with open(fname, 'w', newline='') as f:
    f.writelines(new_lines)

print(f'Removed {len(removed)} lines:')
for r in removed:
    print(f'  - {r.strip()}')

print(f'\nTotal lines: {len(new_lines)}')

# Verify
with open(fname, 'r') as f:
    verify = f.read()
print('\n=== Verification ===')
print('NvRSV9Fh   still present:', 'NvRSV9Fh' in verify)
print('NvRSVUSER  still present:', 'NvRSVUSER' in verify)
print('rgMGNopt   still present:', 'rgMGNopt' in verify)
print('EFUSE_MRGN_OPT in instance:', 'EFUSE_MRGN_OPT' in verify)
