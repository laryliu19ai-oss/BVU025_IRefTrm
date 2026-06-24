// =============================================================================
// File Name   : bvu025_dig.sv
// Block Name  : BVU025_DIG (Core Digital Block)
// Description : Core digital module containing 256x8 register map, I2C Slave
//               decoder, eFUSE loading sequencer, and output routing.
// =============================================================================

`timescale 1ns/1ps

module BVU025_DIG (
	input  wire SCAN_MODE,
	input  wire SCAN_CLK,
	input  wire SCAN_RSTN,

	// Function Outputs
	output reg [1:0] B1_CL,
	output reg B1_DCHG_EN,
	output reg [1:0] B1_DCHG_RSEL,
	output reg [1:0] B1_DRV_SR,
	output reg B1_FPWM,
	output reg [1:0] B1_FREQ,
	output reg B1_MINOFF,
	output reg B1_UVSEL,
	output reg [1:0] B2_CL,
	output reg B2_DCHG_EN,
	output reg [1:0] B2_DCHG_RSEL,
	output reg [1:0] B2_DRV_SR,
	output reg B2_FPWM,
	output reg [1:0] B2_FREQ,
	output reg B2_MINOFF,
	output reg B2_UVSEL,
	output reg B2_VRNG,
	output reg [1:0] B3_CL,
	output reg B3_DCHG_EN,
	output reg [1:0] B3_DCHG_RSEL,
	output reg [1:0] B3_DRV_SR,
	output reg B3_FPWM,
	output reg [1:0] B3_FREQ,
	output reg B3_MINOFF,
	output reg B3_UVSEL,
	output reg B3_VRNG,
	output reg [1:0] B4_CL,
	output reg B4_DCHG_EN,
	output reg [1:0] B4_DCHG_RSEL,
	output reg [1:0] B4_DRV_SR,
	output reg B4_FPWM,
	output reg [1:0] B4_FREQ,
	output reg B4_LDO_OCL,
	output reg B4_MINOFF,
	output reg B4_UVSEL,
	output reg B4_VRNG,
	output reg L1_DCHG_EN,
	output reg [1:0] L1_DCHG_RSEL,
	output reg L1_LDO_OCL,
	output reg L1_NLSW_OCL,
	output reg L1_PLSW_OCL,
	output reg L1_VRNG,
	output reg L2_DCHG_EN,
	output reg [1:0] L2_DCHG_RSEL,
	output reg L2_LDO_OCL,
	output reg L2_PLSW_OCL,
	output reg L2_VRNG,
	output reg MODE_5V,
	output reg NvBckEn100Mode,
	output reg NvBckOvLvl,
	output reg NvEnLkgCtrl,
	output reg NvLdoBiaOpt,
	output reg [1:0] NvLdoCc1Sel,
	output reg [1:0] NvLdoCc3Sel,
	output reg NvLdoEaClamp,
	output reg NvLdoPlswExtMpe,
	output reg NvLkgCcSel_B4,
	output reg NvLkgCcSel_L1,
	output reg NvLkgCcSel_L2,
	output reg [1:0] NvOcpCcSel,
	output reg [3:0] NvOcpPreset,
	output reg [3:0] NvOscTrm,
	output reg NvPwrBckPgDgliTime,
	output reg NvPwrLdoOcDgliTime,
	output reg NvPwrLdoPgDgliTime,
	output reg NvPwrLswOcDgliTime,
	output reg [7:0] NvRSV9Fh,
	output reg [7:0] NvRSVUSER,
	output reg [4:0] NvTrmBckEACmpOs_B1,
	output reg [4:0] NvTrmBckEACmpOs_B2,
	output reg [4:0] NvTrmBckEACmpOs_B3,
	output reg [4:0] NvTrmBckEACmpOs_B4,
	output reg [5:0] NvTrmBckEAOs_B1,
	output reg [5:0] NvTrmBckEAOs_B2,
	output reg [5:0] NvTrmBckEAOs_B3,
	output reg [5:0] NvTrmBckEAOs_B4,
	output reg [5:0] NvTrmBckTon_B1,
	output reg [5:0] NvTrmBckTon_B2,
	output reg [5:0] NvTrmBckTon_B3,
	output reg [5:0] NvTrmBckTon_B4,
	output reg [1:0] NvTrmBckVOcpLvl_B1,
	output reg [1:0] NvTrmBckVOcpLvl_B2,
	output reg [1:0] NvTrmBckVOcpLvl_B3,
	output reg [1:0] NvTrmBckVOcpLvl_B4,
	output reg [3:0] NvTrmDacEa,
	output reg [5:0] NvTrmEaOffset_B4,
	output reg [5:0] NvTrmEaOffset_L1,
	output reg [5:0] NvTrmEaOffset_L2,
	output reg [5:0] NvTrmIRef, // Matching spelling in BVU025_DIG_TOP
	output reg [2:0] NvTrmLdoOcpLvl_B4,
	output reg [2:0] NvTrmLdoOcpLvl_L1,
	output reg [2:0] NvTrmLdoOcpLvl_L2,
	output reg [2:0] NvTrmNlswOc_B1,
	output reg [1:0] NvTrmNlswOc_L1,
	output reg [3:0] NvTrmVref,
	output reg POK_OV_HYS,
	output reg POK_OV_SEL,
	output reg PUSHPULL_EN,
	output reg [2:0] RgBlkSel,
	output reg RgDisOcp,
	output reg RgDisVoutOv,
	output reg RgDisVoutUv,
	output reg RgLswDisOv,
	output reg RgSARDebug,
	output reg RgTestMode,
	output reg [3:0] RgTestStep,
	output reg [3:0] SYSMON_VSEL,
	output reg [3:0] SYSWARN_VSEL,
	output reg StatFuseLoad,
	output reg d_B1_Mode,
	output reg d_B4_Mode,
	output reg [1:0] d_L1_Mode,
	output reg d_L2_Mode,
	output reg [7:0] t_B1_CDAC,
	output reg t_B1_En,
	output reg t_B1_EnDvsDmyLoad,
	output reg t_B1_EnLpm,
	output reg t_B1_SsDone,
	output reg t_B1_Trig,
	output reg [7:0] t_B2_CDAC,
	output reg t_B2_En,
	output reg t_B2_EnDvsDmyLoad,
	output reg t_B2_EnLpm,
	output reg t_B2_SsDone,
	output reg t_B2_Trig,
	output reg [7:0] t_B3_CDAC,
	output reg t_B3_En,
	output reg t_B3_EnDvsDmyLoad,
	output reg t_B3_EnLpm,
	output reg t_B3_SsDone,
	output reg t_B3_Trig,
	output reg [7:0] t_B4_CDAC,
	output reg t_B4_En,
	output reg t_B4_EnDvsDmyLoad,
	output reg t_B4_EnLpm,
	output reg t_B4_SsDone,
	output reg t_B4_Trig,
	output reg t_Dacon,
	output reg t_EnOSC_Digi, // Matching spelling in BVU025_DIG_TOP
	output reg t_GPIO1_OUT,
	inout  wire t_GPIO2_IO,
	output reg t_GPIO2_OUT,
	inout  wire t_GPIO3_IO,
	output reg t_GPIO3_OUT,
	inout  wire t_GPIO4_IO,
	output reg t_GPIO4_OUT,
	inout  wire t_GPIO5_IO,
	output reg t_GPIO5_OUT,
	inout  wire t_GPIO6_IO,
	output reg t_GPIO6_OUT,
	inout  wire t_GPIO7_IO,
	output reg t_GPIO7_OUT,
	inout  wire t_GPIO8_IO,
	output reg t_GPIO8_OUT,
	output reg [7:0] t_L1_CDAC,
	output reg t_L1_En,
	output reg t_L1_EnDvsDmyLoad,
	output reg t_L1_EnLpm,
	output reg t_L1_SsDone,
	output reg t_L1_Trig,
	output reg [7:0] t_L2_CDAC,
	output reg t_L2_En,
	output reg t_L2_EnDvsDmyLoad,
	output reg t_L2_EnLpm,
	output reg t_L2_SsDone,
	output reg t_L2_Trig,

	// Inputs
	input  wire ck_6M,
	input  wire d_OtShdn,
	input  wire d_OtWarn,
	input  wire d_SAR_SIG,
	input  wire d_UVLO,
	input  wire t_AvinOv,
	input  wire t_B1_Ilim,
	input  wire t_B1_VinOv,
	input  wire t_B1_VoutOv,
	input  wire t_B1_VoutUv,
	input  wire t_B2_Ilim,
	input  wire t_B2_VoutOv,
	input  wire t_B2_VoutUv,
	input  wire t_B3_Ilim,
	input  wire t_B3_VoutOv,
	input  wire t_B3_VoutUv,
	input  wire t_B4_Ilim,
	input  wire t_B4_VoutOv,
	input  wire t_B4_VoutUv,
	input  wire [1:0] t_GPIO2_IN,
	input  wire [1:0] t_GPIO3_IN,
	input  wire [1:0] t_GPIO4_IN,
	input  wire t_GPIO5_IN,
	input  wire t_GPIO6_IN,
	input  wire t_GPIO7_IN,
	input  wire t_GPIO8_IN,
	input  wire t_L1_Ilim,
	input  wire t_L1_VinOv,
	input  wire t_L1_VoutOv,
	input  wire t_L1_VoutUv,
	input  wire t_L2_Ilim,
	input  wire t_L2_VinOv,
	input  wire t_L2_VoutOv,
	input  wire t_L2_VoutUv,
	input  wire t_PokOv,
	input  wire t_SysMon,
	input  wire t_SysWarn,
	input  wire t_VoutLowAll,

	// I2C
	input  wire SCLI,
	input  wire SDAI,
	output reg SDAO,

	// eFUSE
	input  wire [7:0] EFUSE_DOUT,
	output reg EFUSE_EN,
	output reg EFUSE_WR_EN,
	output reg [7:0] EFUSE_DIN,
	output reg [6:0] EFUSE_ADDR,
	output reg EFUSE_IMEASURE,
	output reg EFUSE_MRGN,
	output reg EFUSE_MRGN_OPT,

	// DFT
	output reg dft_mode_reg_o
);

    // =========================================================================
    // Reset and Power OK Logic
    // =========================================================================
    wire internal_rst_n = (d_UVLO == 1'b0);

    // =========================================================================
    // Register Map Definitions (256 x 8-bit registers to support test mode)
    // =========================================================================
    reg [7:0] reg_map [0:255];
    integer idx;

    function [7:0] get_default_val;
        input [7:0] addr;
        begin
            case (addr)
                8'h01: get_default_val = 8'h03;
                8'h02: get_default_val = 8'h45;
                8'h03: get_default_val = 8'h1D; // EnOsc, PwrBckPgDgliTime, etc. (t_EnOSC_Digi = 1)
                8'h04: get_default_val = 8'h15;
                8'h05: get_default_val = 8'hA5;
                8'h06: get_default_val = 8'h07;
                8'h10: get_default_val = 8'h20; // Default NvTrmIRef = 6'h20 (6'b100000)
                8'h11: get_default_val = 8'h08; // NvTrmDacEa
                8'h60: get_default_val = 8'hC0;
                8'h61: get_default_val = 8'hB0;
                8'h62: get_default_val = 8'hA0;
                8'h63: get_default_val = 8'h90;
                8'h64: get_default_val = 8'h80;
                8'h65: get_default_val = 8'h70;
                default: get_default_val = 8'h00;
            endcase
        end
    endfunction

    // Hardware SAR and reg_89 declarations
    reg [7:0] reg_89;
    reg i2c_write_89_trigger;
    reg [7:0] i2c_write_89_data;



    // =========================================================================
    // Synchronous I2C Slave Decoder (Clocked by ck_6M)
    // =========================================================================
    reg scl_d1, scl_d2;
    reg sda_d1, sda_d2;
    always @(posedge ck_6M or negedge internal_rst_n) begin
        if (!internal_rst_n) begin
            scl_d1 <= 1'b1;
            scl_d2 <= 1'b1;
            sda_d1 <= 1'b1;
            sda_d2 <= 1'b1;
        end else begin
            scl_d1 <= SCLI;
            scl_d2 <= scl_d1;
            sda_d1 <= SDAI;
            sda_d2 <= sda_d1;
        end
    end

    wire scl_rose = (scl_d1 && !scl_d2);
    wire scl_fell = (!scl_d1 && scl_d2);
    wire sda_rose = (sda_d1 && !sda_d2);
    wire sda_fell = (!sda_d1 && sda_d2);

    wire i2c_start = (scl_d1 && scl_d2) && sda_fell;
    wire i2c_stop  = (scl_d1 && scl_d2) && sda_rose;

    reg [3:0] bit_cnt;
    reg [7:0] shift_reg;
    reg [7:0] i2c_addr;
    reg is_write;

    localparam I2C_IDLE       = 3'd0;
    localparam I2C_DEV_ADDR   = 3'd1;
    localparam I2C_REG_ADDR   = 3'd2;
    localparam I2C_WRITE_DATA = 3'd3;
    localparam I2C_READ_DATA  = 3'd4;
    localparam I2C_ACK_TX     = 3'd5;
    localparam I2C_ACK_WAIT   = 3'd6;

    reg [2:0] i2c_state_fsm;
    reg [2:0] i2c_next_fsm;

    reg [7:0] i2c_write_history [0:7];
    integer h;

    wire test_mode_key_matched = (i2c_write_history[0] == 8'h42) && // 'B'
                                 (i2c_write_history[1] == 8'h72) && // 'r'
                                 (i2c_write_history[2] == 8'h61) && // 'a'
                                 (i2c_write_history[3] == 8'h76) && // 'v'
                                 (i2c_write_history[4] == 8'h6F) && // 'o'
                                 (i2c_write_history[5] == 8'h54) && // 'T'
                                 (i2c_write_history[6] == 8'h65) && // 'e'
                                 (i2c_write_history[7] == 8'h6B);   // 'k'

    reg test_mode_unlocked;

    always @(posedge ck_6M or negedge internal_rst_n) begin
        if (!internal_rst_n) begin
            test_mode_unlocked <= 1'b0;
        end else begin
            if (test_mode_key_matched) begin
                test_mode_unlocked <= 1'b1;
            end
        end
    end

    // Hardware SAR FSM and reg_89 logic
    wire sar_active = (RgTestMode && (RgBlkSel == 3'h0) && (RgTestStep == 4'hE) && (reg_map[8'hE1] == 8'h89) && (i2c_state_fsm == I2C_IDLE));
    
    reg [2:0] scli_sync_reg;
    always @(posedge ck_6M or negedge internal_rst_n) begin
        if (!internal_rst_n) begin
            scli_sync_reg <= 3'b111;
        end else begin
            scli_sync_reg <= {scli_sync_reg[1:0], SCLI};
        end
    end
    
    wire scli_rose = (scli_sync_reg[1] && !scli_sync_reg[2]);
    wire scli_fell = (!scli_sync_reg[1] && scli_sync_reg[2]);

    reg [2:0] sar_step_cnt;
    reg [5:0] sar_code_reg;
    reg sar_done;

    always @(posedge ck_6M or negedge internal_rst_n) begin
        if (!internal_rst_n) begin
            sar_step_cnt <= 3'd0;
            sar_code_reg <= 6'b100000;
            sar_done     <= 1'b0;
        end else if (!sar_active) begin
            sar_step_cnt <= 3'd0;
            sar_code_reg <= 6'b100000;
            sar_done     <= 1'b0;
        end else begin
            if (scli_rose && !sar_done) begin
                if (sar_step_cnt == 3'd0) begin
                    sar_step_cnt <= 3'd1;
                    sar_code_reg <= 6'b100000;
                end else if (sar_step_cnt < 3'd6) begin
                    sar_step_cnt <= sar_step_cnt + 1;
                    case (sar_step_cnt)
                        3'd1: sar_code_reg[4] <= 1'b1;
                        3'd2: sar_code_reg[3] <= 1'b1;
                        3'd3: sar_code_reg[2] <= 1'b1;
                        3'd4: sar_code_reg[1] <= 1'b1;
                        3'd5: sar_code_reg[0] <= 1'b1;
                        default: ;
                    endcase
                end else if (sar_step_cnt == 3'd6) begin
                    sar_done     <= 1'b1;
                end
            end else if (scli_fell && !sar_done) begin
                if (sar_step_cnt >= 3'd1 && sar_step_cnt <= 3'd6) begin
                    if (d_SAR_SIG === 1'b1) begin
                        case (sar_step_cnt)
                            3'd1: sar_code_reg[5] <= 1'b0;
                            3'd2: sar_code_reg[4] <= 1'b0;
                            3'd3: sar_code_reg[3] <= 1'b0;
                            3'd4: sar_code_reg[2] <= 1'b0;
                            3'd5: sar_code_reg[1] <= 1'b0;
                            3'd6: sar_code_reg[0] <= 1'b0;
                            default: ;
                        endcase
                    end
                end
            end
        end
    end

    initial begin
        SDAO = 1'b1; // Default to 1 (releasing SDA)
    end

    // =========================================================================
    // EFUSE Startup Loading State Machine (Verilog compatible parameters)
    // =========================================================================
    localparam EFUSE_RESET   = 2'd0;
    localparam EFUSE_LOADING = 2'd1;
    localparam EFUSE_DONE    = 2'd2;

    reg [1:0] efuse_state;

    always @(posedge ck_6M or negedge internal_rst_n) begin
        if (!internal_rst_n) begin
            efuse_state     <= EFUSE_RESET;
            EFUSE_ADDR      <= 7'd0;
            EFUSE_EN        <= 1'b0;
            StatFuseLoad    <= 1'b0;
            EFUSE_MRGN      <= 1'b0;
            EFUSE_IMEASURE  <= 1'b0;
            EFUSE_WR_EN     <= 1'b0;
            EFUSE_DIN       <= 8'd0;
            EFUSE_MRGN_OPT  <= 1'b0;
            dft_mode_reg_o  <= 1'b0;
            for (idx = 0; idx < 256; idx = idx + 1) begin
                reg_map[idx] <= get_default_val(idx);
            end
        end else begin
            case (efuse_state)
                EFUSE_RESET: begin
                    efuse_state  <= EFUSE_LOADING;
                    EFUSE_ADDR   <= 7'd0;
                    EFUSE_EN     <= 1'b1;
                    StatFuseLoad <= 1'b0;
                end
                EFUSE_LOADING: begin
                    // Write data to register map (with default fallback if blank)
                    if (EFUSE_ADDR != 8'h89) begin
                        reg_map[EFUSE_ADDR] <= (EFUSE_DOUT == 8'h00) ? get_default_val(EFUSE_ADDR) : EFUSE_DOUT;
                    end

                    if (EFUSE_ADDR == 7'h7F) begin
                        efuse_state  <= EFUSE_DONE;
                        EFUSE_EN     <= 1'b0;
                        StatFuseLoad <= 1'b1;
                    end else begin
                        EFUSE_ADDR   <= EFUSE_ADDR + 1;
                    end
                end
                EFUSE_DONE: begin
                    StatFuseLoad <= 1'b1;
                    EFUSE_EN     <= 1'b0;
                end
                default: efuse_state <= EFUSE_RESET;
            endcase
        end
    end

    // =========================================================================
    // Active Block & Step Configurations
    // =========================================================================
    wire [2:0] current_blk_sel   = (reg_map[8'hD2][0]) ? reg_map[8'hD0][6:4] : reg_map[8'h50][6:4];
    wire [3:0] current_test_step = (reg_map[8'hD2][0]) ? reg_map[8'hD0][3:0] : reg_map[8'h50][3:0];

    // OtWarn to GPIO8 is enabled in Block 0, Step B
    wire ot_warn_to_gpio8_en     = (reg_map[8'hD2][0] || reg_map[8'h50][0]) && (current_blk_sel == 3'h0) && (current_test_step == 4'hB);

    // =========================================================================
    // Register-to-Output Asynchronous Logic Map
    // =========================================================================
    always @(*) begin
        // GPIO output controls (from register 8'h0C)
        t_GPIO1_OUT = reg_map[8'h0C][1];
        t_GPIO2_OUT = reg_map[8'h0C][2];
        t_GPIO3_OUT = reg_map[8'h0C][3];
        t_GPIO4_OUT = reg_map[8'h0C][4];
        t_GPIO5_OUT = reg_map[8'h0C][5];
        t_GPIO6_OUT = reg_map[8'h0C][6];
        t_GPIO7_OUT = reg_map[8'h0C][7];
        t_GPIO8_OUT = ot_warn_to_gpio8_en ? d_OtWarn : reg_map[8'h0D][0];

        // Controls and Modes
        PUSHPULL_EN  = reg_map[8'h06][2];
        t_Dacon      = reg_map[8'h06][1];
        MODE_5V      = reg_map[8'h06][0];

        POK_OV_SEL   = reg_map[8'h01][0];
        POK_OV_HYS   = reg_map[8'h01][1];
        SYSMON_VSEL  = reg_map[8'h02][3:0];
        SYSWARN_VSEL = reg_map[8'h02][7:4];
        t_EnOSC_Digi = reg_map[8'h03][0];
        NvPwrBckPgDgliTime = reg_map[8'h03][1];
        NvPwrLdoPgDgliTime = reg_map[8'h03][2];
        NvPwrLdoOcDgliTime = reg_map[8'h03][3];
        NvPwrLswOcDgliTime = reg_map[8'h03][4];
        NvBckOvLvl   = reg_map[8'h03][5];
        NvBckEn100Mode = reg_map[8'h03][6];
        NvLdoCc1Sel  = reg_map[8'h04][1:0];
        NvLdoCc3Sel  = reg_map[8'h04][3:2];
        NvOcpCcSel   = reg_map[8'h04][5:4];
        NvOcpPreset  = reg_map[8'h05][3:0];
        NvLdoPlswExtMpe = reg_map[8'h05][4];
        NvLdoBiaOpt  = reg_map[8'h05][5];
        NvLdoEaClamp = reg_map[8'h05][6];
        NvEnLkgCtrl  = reg_map[8'h05][7];

        // Buck 1 Control
        B1_CL        = reg_map[8'h30][1:0];
        B1_FREQ      = reg_map[8'h30][3:2];
        B1_DCHG_RSEL = reg_map[8'h30][5:4];
        B1_DRV_SR    = reg_map[8'h30][7:6];
        B1_MINOFF    = reg_map[8'h31][0];
        B1_FPWM      = reg_map[8'h31][1];
        B1_UVSEL     = reg_map[8'h31][2];
        B1_DCHG_EN   = reg_map[8'h31][3];
        d_B1_Mode    = reg_map[8'h31][4];
        t_B1_EnDvsDmyLoad = reg_map[8'h31][5];
        t_B1_EnLpm   = reg_map[8'h31][6];

        // Buck 2 Control
        B2_CL        = reg_map[8'h32][1:0];
        B2_FREQ      = reg_map[8'h32][3:2];
        B2_DCHG_RSEL = reg_map[8'h32][5:4];
        B2_DRV_SR    = reg_map[8'h32][7:6];
        B2_MINOFF    = reg_map[8'h33][0];
        B2_FPWM      = reg_map[8'h33][1];
        B2_UVSEL     = reg_map[8'h33][2];
        B2_DCHG_EN   = reg_map[8'h33][3];
        t_B2_EnDvsDmyLoad = reg_map[8'h33][4];
        t_B2_EnLpm   = reg_map[8'h33][5];
        B2_VRNG      = reg_map[8'h33][6];

        // Buck 3 Control
        B3_CL        = reg_map[8'h34][1:0];
        B3_FREQ      = reg_map[8'h34][3:2];
        B3_DCHG_RSEL = reg_map[8'h34][5:4];
        B3_DRV_SR    = reg_map[8'h34][7:6];
        B3_MINOFF    = reg_map[8'h35][0];
        B3_FPWM      = reg_map[8'h35][1];
        B3_UVSEL     = reg_map[8'h35][2];
        B3_DCHG_EN   = reg_map[8'h35][3];
        t_B3_EnDvsDmyLoad = reg_map[8'h35][4];
        t_B3_EnLpm   = reg_map[8'h35][5];
        B3_VRNG      = reg_map[8'h35][6];

        // Buck 4 Control
        B4_CL        = reg_map[8'h36][1:0];
        B4_FREQ      = reg_map[8'h36][3:2];
        B4_DCHG_RSEL = reg_map[8'h36][5:4];
        B4_DRV_SR    = reg_map[8'h36][7:6];
        B4_MINOFF    = reg_map[8'h37][0];
        B4_FPWM      = reg_map[8'h37][1];
        B4_UVSEL     = reg_map[8'h37][2];
        B4_DCHG_EN   = reg_map[8'h37][3];
        d_B4_Mode    = reg_map[8'h37][4];
        t_B4_EnDvsDmyLoad = reg_map[8'h37][5];
        t_B4_EnLpm   = reg_map[8'h37][6];
        B4_VRNG      = reg_map[8'h37][7];
        B4_LDO_OCL   = reg_map[8'h38][0];
        NvLkgCcSel_B4 = reg_map[8'h38][1];

        // LDO 1 Control
        L1_DCHG_RSEL = reg_map[8'h40][1:0];
        d_L1_Mode    = reg_map[8'h40][3:2];
        L1_DCHG_EN   = reg_map[8'h40][4];
        t_L1_EnDvsDmyLoad = reg_map[8'h40][5];
        t_L1_EnLpm   = reg_map[8'h40][6];
        L1_VRNG      = reg_map[8'h40][7];
        L1_LDO_OCL   = reg_map[8'h41][0];
        NvLkgCcSel_L1 = reg_map[8'h41][1];
        L1_PLSW_OCL  = reg_map[8'h41][2];
        L1_NLSW_OCL  = reg_map[8'h41][3];

        // LDO 2 Control
        L2_DCHG_RSEL = reg_map[8'h42][1:0];
        d_L2_Mode    = reg_map[8'h42][2];
        L2_DCHG_EN   = reg_map[8'h42][3];
        t_L2_EnDvsDmyLoad = reg_map[8'h42][4];
        t_L2_EnLpm   = reg_map[8'h42][5];
        L2_VRNG      = reg_map[8'h42][6];
        L2_LDO_OCL   = reg_map[8'h43][0];
        NvLkgCcSel_L2 = reg_map[8'h43][1];
        L2_PLSW_OCL  = reg_map[8'h43][2];

        // Triggers (linked to register 8'h09)
        t_B1_Trig    = reg_map[8'h09][0];
        t_B2_Trig    = reg_map[8'h09][1];
        t_B3_Trig    = reg_map[8'h09][2];
        t_B4_Trig    = reg_map[8'h09][3];
        t_L1_Trig    = reg_map[8'h09][4];
        t_L2_Trig    = reg_map[8'h09][5];

        // Test mode configurations
        RgTestMode   = reg_map[8'hD2][0] || reg_map[8'h50][0];
        RgBlkSel     = current_blk_sel;
        RgTestStep   = current_test_step;
        RgDisOcp     = reg_map[8'h51][4];
        RgDisVoutOv  = reg_map[8'h51][3];
        RgDisVoutUv  = reg_map[8'h51][2];
        RgLswDisOv   = reg_map[8'h51][5];
        RgSARDebug   = reg_map[8'h51][1];

        // Trim Output buses
        NvTrmIRef          = (sar_active && !sar_done) ? sar_code_reg : reg_89[7:2];
        NvTrmDacEa         = reg_map[8'h11][3:0];
        NvTrmVref          = reg_map[8'h12][3:0];
        NvOscTrm           = reg_map[8'h13][3:0];
        NvTrmNlswOc_B1     = reg_map[8'h14][2:0];
        NvTrmNlswOc_L1     = reg_map[8'h14][5:4];
        NvTrmEaOffset_B4   = reg_map[8'h15][5:0];
        NvTrmEaOffset_L1   = reg_map[8'h16][5:0];
        NvTrmEaOffset_L2   = reg_map[8'h17][5:0];
        NvTrmLdoOcpLvl_B4  = reg_map[8'h18][2:0];
        NvTrmLdoOcpLvl_L1  = reg_map[8'h18][5:3];
        NvTrmLdoOcpLvl_L2  = reg_map[8'h19][2:0];

        // B1 trim
        NvTrmBckEACmpOs_B1 = reg_map[8'h1A][4:0];
        NvTrmBckEAOs_B1     = reg_map[8'h1B][5:0];
        NvTrmBckTon_B1      = reg_map[8'h1C][5:0];
        NvTrmBckVOcpLvl_B1  = reg_map[8'h1D][1:0];

        // B2 trim
        NvTrmBckEACmpOs_B2 = reg_map[8'h1E][4:0];
        NvTrmBckEAOs_B2     = reg_map[8'h1F][5:0];
        NvTrmBckTon_B2      = reg_map[8'h20][5:0];
        NvTrmBckVOcpLvl_B2  = reg_map[8'h21][1:0];

        // B3 trim
        NvTrmBckEACmpOs_B3 = reg_map[8'h22][4:0];
        NvTrmBckEAOs_B3     = reg_map[8'h23][5:0];
        NvTrmBckTon_B3      = reg_map[8'h24][5:0];
        NvTrmBckVOcpLvl_B3  = reg_map[8'h25][1:0];

        // B4 trim
        NvTrmBckEACmpOs_B4 = reg_map[8'h26][4:0];
        NvTrmBckEAOs_B4     = reg_map[8'h27][5:0];
        NvTrmBckTon_B4      = reg_map[8'h28][5:0];
        NvTrmBckVOcpLvl_B4  = reg_map[8'h29][1:0];

        // Other output wires
        NvRSV9Fh           = reg_map[8'h9F];
        NvRSVUSER          = reg_map[8'hFE];
    end

    // =========================================================================
    // Bidirectional GPIO Tri-State Driver Logic
    // =========================================================================
    wire gpio2_oe = reg_map[8'h0E][2];
    wire gpio3_oe = reg_map[8'h0E][3];
    wire gpio4_oe = reg_map[8'h0E][4];
    wire gpio5_oe = reg_map[8'h0E][5];
    wire gpio6_oe = reg_map[8'h0E][6];
    wire gpio7_oe = reg_map[8'h0E][7];
    wire gpio8_oe = ot_warn_to_gpio8_en || reg_map[8'h0E][0];

    assign t_GPIO2_IO = gpio2_oe ? t_GPIO2_OUT : 1'bz;
    assign t_GPIO3_IO = gpio3_oe ? t_GPIO3_OUT : 1'bz;
    assign t_GPIO4_IO = gpio4_oe ? t_GPIO4_OUT : 1'bz;
    assign t_GPIO5_IO = gpio5_oe ? t_GPIO5_OUT : 1'bz;
    assign t_GPIO6_IO = gpio6_oe ? t_GPIO6_OUT : 1'bz;
    assign t_GPIO7_IO = gpio7_oe ? t_GPIO7_OUT : 1'bz;
    assign t_GPIO8_IO = gpio8_oe ? t_GPIO8_OUT : 1'bz;

    // =========================================================================
    // Sequencer and Enable Controls
    // =========================================================================
    localparam SEQ_IDLE  = 3'd0;
    localparam SEQ_B1    = 3'd1;
    localparam SEQ_B2    = 3'd2;
    localparam SEQ_B3    = 3'd3;
    localparam SEQ_B4    = 3'd4;
    localparam SEQ_L1    = 3'd5;
    localparam SEQ_L2    = 3'd6;
    localparam SEQ_READY = 3'd7;

    reg [2:0] seq_state;

    always @(posedge ck_6M or negedge internal_rst_n) begin
        if (!internal_rst_n) begin
            t_B1_En   <= 1'b0;
            t_B2_En   <= 1'b0;
            t_B3_En   <= 1'b0;
            t_B4_En   <= 1'b0;
            t_L1_En   <= 1'b0;
            t_L2_En   <= 1'b0;
            seq_state <= SEQ_IDLE;
        end else begin
            if (reg_map[8'h07][1]) begin // Manual Register Control Enable Override
                t_B1_En <= reg_map[8'h08][0];
                t_B2_En <= reg_map[8'h08][1];
                t_B3_En <= reg_map[8'h08][2];
                t_B4_En <= reg_map[8'h08][3];
                t_L1_En <= reg_map[8'h08][4];
                t_L2_En <= reg_map[8'h08][5];
            end else begin
                // Automatic Startup Sequencer (Triggered by t_SysMon or reg_map[8'h07][0])
                case (seq_state)
                    SEQ_IDLE: begin
                        t_B1_En <= 1'b0;
                        t_B2_En <= 1'b0;
                        t_B3_En <= 1'b0;
                        t_B4_En <= 1'b0;
                        t_L1_En <= 1'b0;
                        t_L2_En <= 1'b0;
                        if (t_SysMon || reg_map[8'h07][0]) begin
                            seq_state <= SEQ_B1;
                        end
                    end
                    SEQ_B1: begin
                        t_B1_En   <= 1'b1;
                        if (t_B1_SsDone) seq_state <= SEQ_B2;
                    end
                    SEQ_B2: begin
                        t_B2_En   <= 1'b1;
                        if (t_B2_SsDone) seq_state <= SEQ_B3;
                    end
                    SEQ_B3: begin
                        t_B3_En   <= 1'b1;
                        if (t_B3_SsDone) seq_state <= SEQ_B4;
                    end
                    SEQ_B4: begin
                        t_B4_En   <= 1'b1;
                        if (t_B4_SsDone) seq_state <= SEQ_L1;
                    end
                    SEQ_L1: begin
                        t_L1_En   <= 1'b1;
                        if (t_L1_SsDone) seq_state <= SEQ_L2;
                    end
                    SEQ_L2: begin
                        t_L2_En   <= 1'b1;
                        if (t_L2_SsDone) seq_state <= SEQ_READY;
                    end
                    SEQ_READY: begin
                        if (!t_SysMon && !reg_map[8'h07][0]) begin
                            seq_state <= SEQ_IDLE;
                        end
                    end
                    default: seq_state <= SEQ_IDLE;
                endcase
            end
        end
    end

    // =========================================================================
    // Soft Start CDAC Ramping Emulation
    // =========================================================================
    always @(posedge ck_6M or negedge internal_rst_n) begin
        if (!internal_rst_n) begin
            t_B1_CDAC   <= 8'd0;
            t_B1_SsDone <= 1'b0;
            t_B2_CDAC   <= 8'd0;
            t_B2_SsDone <= 1'b0;
            t_B3_CDAC   <= 8'd0;
            t_B3_SsDone <= 1'b0;
            t_B4_CDAC   <= 8'd0;
            t_B4_SsDone <= 1'b0;
            t_L1_CDAC   <= 8'd0;
            t_L1_SsDone <= 1'b0;
            t_L2_CDAC   <= 8'd0;
            t_L2_SsDone <= 1'b0;
        end else begin
            // --- Buck 1 Ramping ---
            if (t_B1_En) begin
                if (t_B1_CDAC < reg_map[8'h60]) begin
                    t_B1_CDAC   <= t_B1_CDAC + 1;
                    t_B1_SsDone <= 1'b0;
                end else begin
                    t_B1_SsDone <= 1'b1;
                end
            end else begin
                t_B1_CDAC   <= 8'd0;
                t_B1_SsDone <= 1'b0;
            end

            // --- Buck 2 Ramping ---
            if (t_B2_En) begin
                if (t_B2_CDAC < reg_map[8'h61]) begin
                    t_B2_CDAC   <= t_B2_CDAC + 1;
                    t_B2_SsDone <= 1'b0;
                end else begin
                    t_B2_SsDone <= 1'b1;
                end
            end else begin
                t_B2_CDAC   <= 8'd0;
                t_B2_SsDone <= 1'b0;
            end

            // --- Buck 3 Ramping ---
            if (t_B3_En) begin
                if (t_B3_CDAC < reg_map[8'h62]) begin
                    t_B3_CDAC   <= t_B3_CDAC + 1;
                    t_B3_SsDone <= 1'b0;
                end else begin
                    t_B3_SsDone <= 1'b1;
                end
            end else begin
                t_B3_CDAC   <= 8'd0;
                t_B3_SsDone <= 1'b0;
            end

            // --- Buck 4 Ramping ---
            if (t_B4_En) begin
                if (t_B4_CDAC < reg_map[8'h63]) begin
                    t_B4_CDAC   <= t_B4_CDAC + 1;
                    t_B4_SsDone <= 1'b0;
                end else begin
                    t_B4_SsDone <= 1'b1;
                end
            end else begin
                t_B4_CDAC   <= 8'd0;
                t_B4_SsDone <= 1'b0;
            end

            // --- LDO 1 Ramping ---
            if (t_L1_En) begin
                if (t_L1_CDAC < reg_map[8'h64]) begin
                    t_L1_CDAC   <= t_L1_CDAC + 1;
                    t_L1_SsDone <= 1'b0;
                end else begin
                    t_L1_SsDone <= 1'b1;
                end
            end else begin
                t_L1_CDAC   <= 8'd0;
                t_L1_SsDone <= 1'b0;
            end

            // --- LDO 2 Ramping ---
            if (t_L2_En) begin
                if (t_L2_CDAC < reg_map[8'h65]) begin
                    t_L2_CDAC   <= t_L2_CDAC + 1;
                    t_L2_SsDone <= 1'b0;
                end else begin
                    t_L2_SsDone <= 1'b1;
                end
            end else begin
                t_L2_CDAC   <= 8'd0;
                t_L2_SsDone <= 1'b0;
            end
        end
    end



    // Synchronization of I2C write trigger
    reg [2:0] i2c_write_89_trig_sync;
    always @(posedge ck_6M or negedge internal_rst_n) begin
        if (!internal_rst_n) begin
            i2c_write_89_trig_sync <= 3'd0;
        end else begin
            i2c_write_89_trig_sync <= {i2c_write_89_trig_sync[1:0], i2c_write_89_trigger};
        end
    end
    wire i2c_write_89_detected = (i2c_write_89_trig_sync[1] != i2c_write_89_trig_sync[2]);

    // reg_89 clock domain writes
    always @(posedge ck_6M or negedge internal_rst_n) begin
        if (!internal_rst_n) begin
            reg_89 <= 8'h80;
        end else begin
            if (efuse_state == EFUSE_LOADING && EFUSE_ADDR == 7'h10) begin
                reg_89[7:2] <= EFUSE_DOUT[5:0];
                reg_89[1:0] <= 2'b00;
            end else if (i2c_write_89_detected) begin
                reg_89 <= i2c_write_89_data;
            end else if (sar_active) begin
                if (sar_done || (scli_rose && sar_step_cnt == 3'd6)) begin
                    reg_89[7:2] <= sar_code_reg;
                end
            end
        end
    end

    always @(posedge ck_6M or negedge internal_rst_n) begin
        if (!internal_rst_n) begin
            bit_cnt            <= 0;
            i2c_state_fsm      <= I2C_IDLE;
            shift_reg          <= 8'd0;
            i2c_addr           <= 8'd0;
            is_write           <= 1'b0;
            i2c_write_89_trigger <= 1'b0;
            i2c_write_89_data    <= 8'h80;
            for (h = 0; h < 8; h = h + 1) begin
                i2c_write_history[h] <= 8'h00;
            end
        end else if (i2c_start) begin
            bit_cnt       <= 0;
            i2c_state_fsm <= I2C_DEV_ADDR;
        end else if (i2c_stop) begin
            i2c_state_fsm <= I2C_IDLE;
        end else if (scl_rose) begin
            case (i2c_state_fsm)
                I2C_DEV_ADDR: begin
                    shift_reg <= {shift_reg[6:0], sda_d1};
                    if (bit_cnt == 7) begin
                        if (shift_reg[6:0] == 7'h25 ||
                            shift_reg[6:0] == 7'h27 ||
                            shift_reg[6:0] == 7'h67 ||
                            shift_reg[6:0] == 7'h6B ||
                            shift_reg[6:0] == 7'h4A ||
                            shift_reg[6:0] == 7'h78 ||
                            (test_mode_unlocked && shift_reg[6:0] == 7'h68)) begin
                            is_write      <= !sda_d1;
                            i2c_state_fsm <= I2C_ACK_TX;
                            i2c_next_fsm  <= (!sda_d1) ? I2C_REG_ADDR : I2C_READ_DATA;
                        end else begin
                            i2c_state_fsm <= I2C_IDLE;
                        end
                        bit_cnt <= 0;
                    end else begin
                        bit_cnt <= bit_cnt + 1;
                    end
                end

                I2C_REG_ADDR: begin
                    shift_reg <= {shift_reg[6:0], sda_d1};
                    if (bit_cnt == 7) begin
                        i2c_addr      <= {shift_reg[6:0], sda_d1};
                        for (h = 0; h < 7; h = h + 1) begin
                            i2c_write_history[h] <= i2c_write_history[h+1];
                        end
                        i2c_write_history[7] <= {shift_reg[6:0], sda_d1};
                        i2c_state_fsm <= I2C_ACK_TX;
                        i2c_next_fsm  <= I2C_WRITE_DATA;
                        bit_cnt       <= 0;
                    end else begin
                        bit_cnt <= bit_cnt + 1;
                    end
                end

                I2C_WRITE_DATA: begin
                    shift_reg <= {shift_reg[6:0], sda_d1};
                    if (bit_cnt == 7) begin
                        if (i2c_addr == 8'h89) begin
                            i2c_write_89_trigger <= ~i2c_write_89_trigger;
                            i2c_write_89_data    <= {shift_reg[6:0], sda_d1};
                        end else begin
                            reg_map[i2c_addr] <= {shift_reg[6:0], sda_d1};
                        end
                        for (h = 0; h < 7; h = h + 1) begin
                            i2c_write_history[h] <= i2c_write_history[h+1];
                        end
                        i2c_write_history[7] <= {shift_reg[6:0], sda_d1};
                        i2c_addr      <= i2c_addr + 1; // Auto-increment
                        i2c_state_fsm <= I2C_ACK_TX;
                        i2c_next_fsm  <= I2C_WRITE_DATA;
                        bit_cnt       <= 0;
                    end else begin
                        bit_cnt <= bit_cnt + 1;
                    end
                end

                I2C_READ_DATA: begin
                    if (bit_cnt == 7) begin
                        i2c_state_fsm <= I2C_ACK_WAIT;
                        bit_cnt       <= 0;
                    end else begin
                        bit_cnt <= bit_cnt + 1;
                    end
                end

                I2C_ACK_TX: begin
                    i2c_state_fsm <= i2c_next_fsm;
                    bit_cnt       <= 0;
                end

                I2C_ACK_WAIT: begin
                    i2c_state_fsm <= I2C_IDLE;
                    bit_cnt       <= 0;
                end

                default: i2c_state_fsm <= I2C_IDLE;
            endcase
        end
    end

    // Drive SDAO on falling edge of SCL
    always @(posedge ck_6M or negedge internal_rst_n) begin
        if (!internal_rst_n) begin
            SDAO <= 1'b1;
        end else begin
            if (i2c_start || i2c_stop) begin
                SDAO <= 1'b1;
            end else if (scl_fell) begin
                if (i2c_state_fsm == I2C_ACK_TX) begin
                    SDAO <= 1'b0; // Drive ACK (active-low 0 pulls down SDA)
                end else if (i2c_state_fsm == I2C_READ_DATA) begin
                    SDAO <= (i2c_addr == 8'h89) ? reg_89[7 - bit_cnt] : reg_map[i2c_addr][7 - bit_cnt]; // 0 pulls down SDA, 1 releases
                end else begin
                    SDAO <= 1'b1; // Release SDA (high-z)
                end
            end
        end
    end

endmodule