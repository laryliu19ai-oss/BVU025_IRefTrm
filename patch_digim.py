#!/usr/bin/env python3
# Patch BVU025_DIG_TOP_DigiM.sv: add missing port declarations

fname = 'BVU025_DIG_TOP_DigiM.sv'

with open(fname, 'r') as f:
    content = f.read()

changed = False

# --- Fix 1: Add NvRSV9Fh [7:0] and NvRSVUSER [7:0] after NvTrmVref ---
old1 = '\toutput\twire\t[3:0] \tNvTrmVref          ,\n\toutput\twire\t\tPOK_OV_HYS'
new1 = '\toutput\twire\t[3:0] \tNvTrmVref          ,\n\toutput\twire\t[7:0] \tNvRSV9Fh           ,\n\toutput\twire\t[7:0] \tNvRSVUSER          ,\n\toutput\twire\t\tPOK_OV_HYS'

if old1 in content:
    content = content.replace(old1, new1, 1)
    print('[OK] NvRSV9Fh / NvRSVUSER [7:0] port declarations added')
    changed = True
else:
    # Check if already patched
    if 'NvRSV9Fh' in content and 'NvRSVUSER' in content:
        print('[SKIP] NvRSV9Fh / NvRSVUSER already present')
    else:
        print('[ERR] Pattern for NvRSV not found - manual check needed')

# --- Fix 2: Add rgMGNopt after rgMGN ---
old2 = '\toutput\twire\t\trgMGN              ,\n\toutput\twire\t\trgWREn'
new2 = '\toutput\twire\t\trgMGN              ,\n\toutput\twire\t\trgMGNopt           ,\n\toutput\twire\t\trgWREn'

if old2 in content:
    content = content.replace(old2, new2, 1)
    print('[OK] rgMGNopt port declaration added')
    changed = True
else:
    if 'rgMGNopt' in content:
        print('[SKIP] rgMGNopt already present')
    else:
        print('[ERR] Pattern for rgMGNopt not found - manual check needed')

if changed:
    with open(fname, 'w', newline='') as f:
        f.write(content)
    print('[DONE] File written successfully')
else:
    print('[INFO] No changes written')

# Verify
with open(fname, 'r') as f:
    verify = f.read()

print()
print('=== Verification ===')
print('NvRSV9Fh   present:', 'NvRSV9Fh' in verify)
print('NvRSVUSER  present:', 'NvRSVUSER' in verify)
print('rgMGNopt   present:', 'rgMGNopt' in verify)
print('Total lines:', verify.count('\n') + 1)
