`timescale 1ns/1ps

// BASE TM14: IRef SAR Trim

`ifndef TB_TOP
  `define TB_TOP                 BVU025_CoSim_BASE_TM14_DigiM
`endif

`ifndef TB_TOP_DIG
  `define TB_TOP_DIG            `TB_TOP.TOP.DIGI.BVU025_DIG
`endif

`ifndef TB_REGBK
  `define TB_REGBK              `TB_TOP_DIG.i_05_regbk_top
`endif

`ifndef TB_REGBK_USER
  `define TB_REGBK_USER         `TB_REGBK.i_04_user_reg
`endif

`ifndef TB_REGBK_USER_MULTI
  `define TB_REGBK_USER_MULTI   `TB_REGBK.i_05_multi_mem_user_reg
`endif

// TB_DIG_INST: BVU025_DIG_TOP instance (port level) - use for force/release bypass
`ifndef TB_DIG_INST
  `define TB_DIG_INST           `TB_TOP.TOP.DIGI
`endif

`ifndef SAR_SIG_PATH
  `define SAR_SIG_PATH          `TB_TOP.TOP.DIGI.d_SAR_SIG
`endif

`ifndef TM_ACCESS_ADDR
  `define TM_ACCESS_ADDR         SLAVEID_TM
`endif

`define FSDB_FILENAME         "/work/users/Lary.liu/simulation/BVU025/BVU025A/BVU025_CoSim_BASE_TM14_DigiM/bench_BVU025_Cosim_BASE_TM14_DigiM.fsdb"
`define VCD_FILENAME          "/work/users/Lary.liu/simulation/BVU025/BVU025A/BVU025_CoSim_BASE_TM14_DigiM/bench_BVU025_Cosim_BASE_TM14_DigiM.vcd"

module bench_BVU025_CoSim_BASE_TM14_DigiM ( SCL_M, SDA_M, dOUT0, dOUT1, dOUT2, dOUT3,
dIN0, dIN1 );

  input dIN0;
  inout SDA_M;
  output dOUT2;
  output SCL_M;
  output dOUT3;
  output dOUT1;
  input dIN1;
  output dOUT0;

  parameter string fsdb_filename = `FSDB_FILENAME;
  parameter string vcd_filename  = `VCD_FILENAME;
  parameter int FSDBDUMP_EN   = 1;

//------------------------------//
//      I2C ID                  //
//------------------------------//
wire	[1:0]	I2C_DEVID_USER_DEFINE;

reg     [6:0]   slave_id_tm     = 7'h68              ;
reg     [7:0]   SLAVEID_TM      = {slave_id_tm , 1'h0} ;

wire     [6:0]   slave_id        ;  
wire     [7:0]   SLAVEID_USER    ;

wire scl;
string TEST_PROC;
reg efuse_rstb;
reg UVLO_tb, SysMon_tb, rstn;
reg sar_clk_en;
reg sar_clk_set;
reg clk_gate_en;
reg [1:0] GPIO2_IN_tb, GPIO3_IN_tb, GPIO4_IN_tb;
reg       GPIO5_IN_tb, GPIO6_IN_tb, GPIO7_IN_tb,GPIO8_IN_tb;
reg [4:0] B1_TSLOT, B2_TSLOT, B3_TSLOT, B4_TSLOT, L1_TSLOT, L2_TSLOT;

reg  [3:0] cnt;

// i2c_model i2c_model ( .sda(SDA_M), .scl(SCL_M) );


// assign I2C_DEVID_USER_DEFINE = test_chip_top.BVU025_DIG_TOP.BVU025_DIG.i_05_regbk_top.i_03_tm_reg.NvI2cAddr_User[1:0];
assign I2C_DEVID_USER_DEFINE=2'd0;

assign	slave_id = (I2C_DEVID_USER_DEFINE == 2'h0 ) ? 7'h25 : 
		     	  (I2C_DEVID_USER_DEFINE == 2'h1 ) ? 7'h27 :
		     	  (I2C_DEVID_USER_DEFINE == 2'h2 ) ? 7'h67 : 7'h6B ;  
assign	SLAVEID_USER    = {slave_id,1'h0} ;


//------------------------------//
//           Chip_top task      //
//------------------------------//
`ifdef LOCAL_SIM
  `include "chip_top_task.v"
`else
  `include "/edata/project/bvu025/USER/lary.liu/SCH/cosim/pattern/BASE_TM14_DigiM/chip_top_task.v"
`endif


// circuits begins here
  assign {dOUT3, dOUT2, dOUT1, dOUT0} = cnt;

  always @(posedge dIN0)
    cnt <= cnt+1;
    
initial begin
  cnt = 4'h0;

  `ifdef LOCAL_SIM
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
  `endif

//force `TB_TOP_DIG.d_B1_Mode                 = 1'd0;
//force `TB_TOP_DIG.d_B4_Mode                 = 1'b0;
//force `TB_TOP_DIG.d_L1_Mode[1:0]            = 2'd0; // L1: PLSW
//force `TB_TOP_DIG.d_L2_Mode                 = 1'd0;

force `TB_TOP_DIG.NvOscTrm                  = 4'b0101;

end


initial begin
  if (FSDBDUMP_EN) begin
    `ifndef LOCAL_SIM
      $fsdbDumpfile (fsdb_filename);
      $fsdbDumpvars(0);
    `endif
    $dumpfile(vcd_filename);
    $dumpvars(0);
  end

end

// -------------------------------------------------------------------------
// Gated Clock & Reset Bypass Logic to Speed Up Co-Simulation
// -------------------------------------------------------------------------
reg tb_mock_clk;

initial begin
    clk_gate_en = 1'b1; // Enable at startup for eFUSE loading
    tb_mock_clk = 1'b0;
    forever begin
        #83.333;
        if (clk_gate_en) begin
            tb_mock_clk = ~tb_mock_clk;
        end else begin
            tb_mock_clk = 1'b0;
        end
    end
end

`ifndef FPGA
initial begin
    // [診斷] 顯示 force 目標路徑，確認 instance 名稱是否正確
    $display("[TB] Forcing ck_6M to: %m TB_DIG_INST = BVU025_CoSim_BASE_TM14_DigiM.TOP.DIGI");
    $display("[TB] If registers don't respond to I2C, verify DIGI instance name in TOP schematic!");
    
    // Force mock clock onto BVU025_DIG ck_6M input port (Core-Level)
    // force `TB_TOP_DIG.ck_6M = tb_mock_clk;
    $display("[TB] Mock clock force disabled - driven by ANA.");
    
    // Force d_UVLO=0 to release digital reset in CoSim
    // (ANA UVLO output may not cross A2D boundary correctly)
    // force `TB_DIG_INST.d_UVLO = 1'b0;
    $display("[TB] d_UVLO force disabled - driven by ANA.");
    
    // Force ck_SDA_OUT to High initially to prevent pulling down SDA during startup
    force `TB_DIG_INST.ck_SDA_OUT = 1'b1;
    
    // [重要] 強制 eFUSE 輸出為 8'h00，防未初始化 X 態污染數位暫存器
    force `TB_TOP.TOP.adDOUT = 8'h00;
    $display("[TB] eFUSE adDOUT forced to 0x00 to prevent X propagation.");
    
    // Release SDAO force after 20us
    #20000;
    release `TB_DIG_INST.ck_SDA_OUT;
    $display("[TB] SDAO force released.");
    
    // Release eFUSE adDOUT after 300us (eFUSE loading should be done by then)
    #280000;
    release `TB_TOP.TOP.adDOUT;
    $display("[TB] eFUSE adDOUT force released at 300us.");
end

// =========================================================================
// I2C Pad to Digital Core Bypass Logic (Bypassing mixed-signal A2D issue)
// =========================================================================
always @(*) begin
    force `TB_DIG_INST.ck_SCL_IN = SCL_M;
end

always @(*) begin
    if ((sda_oe && !sda_out) === 1'b1 || `TB_DIG_INST.ck_SDA_OUT === 1'b0) begin
        force `TB_DIG_INST.ck_SDA_IN = 1'b0;
    end else begin
        force `TB_DIG_INST.ck_SDA_IN = 1'b1;
    end
end

always @(*) begin
    if (`TB_DIG_INST.ck_SDA_OUT === 1'b0) begin
        force SDA_M = 1'b0;
    end else begin
        release SDA_M;
    end
end
`endif


endmodule
