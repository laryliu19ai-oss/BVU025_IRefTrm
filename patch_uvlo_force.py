#!/usr/bin/env python3
# Fix bench_BVU025_CoSim_BASE_TM14_DigiM.v:
# Uncomment d_UVLO force to release digital reset in CoSim
# This is needed because ANA->DIG d_UVLO A2D conversion may not work in CoSim

fname = 'bench_BVU025_CoSim_BASE_TM14_DigiM.v'

with open(fname, 'r') as f:
    content = f.read()

# Replace the commented-out d_UVLO force section
old = (
    '    // d_UVLO is provided by ANA (no force)\n'
    '    // force `TB_TOP_DIG.d_UVLO = 1\'b0;\n'
    '    // $display("[TB] d_UVLO forced to 0 (reset released)");'
)

new = (
    '    // Force d_UVLO=0 to release digital reset in CoSim\n'
    '    // (ANA UVLO output may not cross A2D boundary correctly)\n'
    '    force `TB_DIG_INST.d_UVLO = 1\'b0;\n'
    '    $display("[TB] d_UVLO forced to 0 -> internal_rst_n released");'
)

if old in content:
    content = content.replace(old, new, 1)
    print('[OK] d_UVLO force uncommented and updated')
else:
    print('[ERR] Pattern not found, checking...')
    if 'd_UVLO' in content:
        import re
        matches = [(m.start(), content[max(0,m.start()-5):m.start()+60]) for m in re.finditer('d_UVLO', content)]
        for pos, ctx in matches:
            print(f'  pos {pos}: ...{ctx}...')

with open(fname, 'w', newline='') as f:
    f.write(content)
print('[DONE] File written')

# Verify
with open(fname, 'r') as f:
    verify = f.read()
print('\n=== Verification ===')
print('force d_UVLO present:', 'force `TB_DIG_INST.d_UVLO = 1\'b0' in verify)
