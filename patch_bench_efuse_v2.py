#!/usr/bin/env python3
# Fix bench_BVU025_CoSim_BASE_TM14_DigiM.v:
# 1. Revert eFUSE path to original (remove incorrectly added eFuse1024bits_TopLV3_A01_0)
# 2. Wrap ALL eFUSE hierarchical accesses inside `ifdef LOCAL_SIM
#    so they only run locally and don't cause CUVUNF errors on Cadence workstation

fname = 'bench_BVU025_CoSim_BASE_TM14_DigiM.v'

with open(fname, 'r') as f:
    content = f.read()

# Step 1: Revert our incorrect path addition
content = content.replace(
    'TOP.FUSE.eFuse1024bits_TopLV3_A01_0.efuse_model_top_0',
    'TOP.FUSE.efuse_model_top_0'
)

# Step 2: Replace the problematic initial block section
# The section from $readmemh through all $display statements needs to be
# wrapped in ifdef LOCAL_SIM so workstation CoSim skips the hierarchy access.

old_block = '''  `ifdef LOCAL_SIM
    $readmemh("efuse_init_disable.txt", `TB_TOP.TOP.FUSE.efuse_model_top_0.ini_mem);
  `else
    $readmemh("/edata/project/bvu025/USER/lary.liu/SCH/cosim/pattern/BASE_TM14_DigiM/efuse_init_disable.txt", `TB_TOP.TOP.FUSE.efuse_model_top_0.ini_mem);
  `endif

  $display("reading efuse_init_0.txt");
  $display("i_efuse.init_mem ADR=0x00: %h", `TB_TOP.TOP.FUSE.efuse_model_top_0.ini_mem[8'h0]);
  $display("i_efuse.init_mem ADR=0x01: %h", `TB_TOP.TOP.FUSE.efuse_model_top_0.ini_mem[8'h1]);
  $display("i_efuse.init_mem ADR=0x02: %h", `TB_TOP.TOP.FUSE.efuse_model_top_0.ini_mem[8'h2]);
  $display("i_efuse.init_mem ADR=0x03: %h", `TB_TOP.TOP.FUSE.efuse_model_top_0.ini_mem[8'h3]);
  $display("i_efuse.init_mem ADR=0x40: %h", `TB_TOP.TOP.FUSE.efuse_model_top_0.ini_mem[8'h40]);
  $display("i_efuse.init_mem ADR=0x41: %h", `TB_TOP.TOP.FUSE.efuse_model_top_0.ini_mem[8'h41]);
  $display("i_efuse.init_mem ADR=0x42: %h", `TB_TOP.TOP.FUSE.efuse_model_top_0.ini_mem[8'h42]);
  $display("i_efuse.init_mem ADR=0x43: %h", `TB_TOP.TOP.FUSE.efuse_model_top_0.ini_mem[8'h43]);
  $display("i_efuse.init_mem ADR=0x7C: %h", `TB_TOP.TOP.FUSE.efuse_model_top_0.ini_mem[8'h7C]);
  $display("i_efuse.init_mem ADR=0x7D: %h", `TB_TOP.TOP.FUSE.efuse_model_top_0.ini_mem[8'h7D]);
  $display("i_efuse.init_mem ADR=0x7E: %h", `TB_TOP.TOP.FUSE.efuse_model_top_0.ini_mem[8'h7E]);
  $display("i_efuse.init_mem ADR=0x7F: %h", `TB_TOP.TOP.FUSE.efuse_model_top_0.ini_mem[8'h7F]);'''

new_block = '''  `ifdef LOCAL_SIM
  // LOCAL_SIM: preload eFUSE memory via hierarchical path (iverilog only)
  $readmemh("efuse_init_disable.txt", `TB_TOP.TOP.FUSE.efuse_model_top_0.ini_mem);
  $display("reading efuse_init_0.txt");
  $display("i_efuse.init_mem ADR=0x00: %h", `TB_TOP.TOP.FUSE.efuse_model_top_0.ini_mem[8'h0]);
  $display("i_efuse.init_mem ADR=0x01: %h", `TB_TOP.TOP.FUSE.efuse_model_top_0.ini_mem[8'h1]);
  $display("i_efuse.init_mem ADR=0x02: %h", `TB_TOP.TOP.FUSE.efuse_model_top_0.ini_mem[8'h2]);
  $display("i_efuse.init_mem ADR=0x03: %h", `TB_TOP.TOP.FUSE.efuse_model_top_0.ini_mem[8'h3]);
  $display("i_efuse.init_mem ADR=0x40: %h", `TB_TOP.TOP.FUSE.efuse_model_top_0.ini_mem[8'h40]);
  $display("i_efuse.init_mem ADR=0x41: %h", `TB_TOP.TOP.FUSE.efuse_model_top_0.ini_mem[8'h41]);
  $display("i_efuse.init_mem ADR=0x42: %h", `TB_TOP.TOP.FUSE.efuse_model_top_0.ini_mem[8'h42]);
  $display("i_efuse.init_mem ADR=0x43: %h", `TB_TOP.TOP.FUSE.efuse_model_top_0.ini_mem[8'h43]);
  $display("i_efuse.init_mem ADR=0x7C: %h", `TB_TOP.TOP.FUSE.efuse_model_top_0.ini_mem[8'h7C]);
  $display("i_efuse.init_mem ADR=0x7D: %h", `TB_TOP.TOP.FUSE.efuse_model_top_0.ini_mem[8'h7D]);
  $display("i_efuse.init_mem ADR=0x7E: %h", `TB_TOP.TOP.FUSE.efuse_model_top_0.ini_mem[8'h7E]);
  $display("i_efuse.init_mem ADR=0x7F: %h", `TB_TOP.TOP.FUSE.efuse_model_top_0.ini_mem[8'h7F]);
  `else
  // CoSim: eFUSE AMS block initialized via analog domain, no direct Verilog access needed
  $display("[CoSim] eFUSE initialized via ANA domain - skipping Verilog hierarchical readmemh");
  `endif'''

if old_block in content:
    content = content.replace(old_block, new_block, 1)
    print('[OK] eFUSE block restructured: all hierarchical accesses now inside ifdef LOCAL_SIM')
else:
    print('[ERR] Pattern not found - checking content...')
    if 'efuse_model_top_0' in content:
        print(f'  efuse_model_top_0 occurrences: {content.count("efuse_model_top_0")}')
    if 'eFuse1024bits' in content:
        print(f'  eFuse1024bits occurrences: {content.count("eFuse1024bits")}')

with open(fname, 'w', newline='') as f:
    f.write(content)
print('[DONE] File written')

# Verify
with open(fname, 'r') as f:
    verify = f.read()
print('\n=== Verification ===')
print('eFuse1024bits in file:', 'eFuse1024bits' in verify)
print('efuse_model_top_0 in file:', 'efuse_model_top_0' in verify)
cosim_skip = 'eFUSE initialized via ANA domain' in verify
print('CoSim skip message present:', cosim_skip)
