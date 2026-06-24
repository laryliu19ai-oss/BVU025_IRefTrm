// =============================================================================
// File Name   : efuse_model.sv
// Description : Real behavioral eFUSE model matching schematic and functional view
// =============================================================================

`timescale 1ns/1ps
`define FPGA

module eFuse1024bits_TopLV3_A01 #(
    parameter STR_ADR = 8'h00,
    parameter SIZE = 128
)(
    output wire [7:0] DO,
    inout  wire Gnd,
    inout  wire Sub,
    inout  wire Vdd,
    inout  wire qsAIO,
    input  wire [6:0] A,
    input  wire [7:0] DI,
    input  wire EN,
    input  wire Ifuse,
    input  wire MGN,
    input  wire WR
);

    efuse_model_top #(
        .STR_ADR(STR_ADR),
        .SIZE(SIZE)
    ) efuse_model_top_0 (
        .CLK(1'b0),
        .RSTN(1'b1),
        .EFUSE_EN(EN),
        .ADDR({1'h0, A[6:0]}),
        .DIN(DI),
        .WR_EN(WR),
        .IFUSE(Ifuse),
        .MRGN(MGN),
        .DOUT(DO)
    );

endmodule


module efuse_model_top #(
    parameter STR_ADR = 8'h00,
    parameter SIZE = 128
)(
    input  wire CLK,
    input  wire RSTN,
    input  wire EFUSE_EN,
    input  wire [7:0] ADDR,
    input  wire [7:0] DIN,
    input  wire WR_EN,
    input  wire IFUSE,
    input  wire MRGN,
    output wire [7:0] DOUT
);

    reg [7:0] ini_mem [0:SIZE-1];
    integer i;

    initial begin
        // Initialize all ROM cells to 0
        for (i = 0; i < SIZE; i = i + 1) begin
            ini_mem[i] = 8'h00;
        end
        
        // Default values for BVU025
        ini_mem[8'h10] = 8'h20; // Default NvTrmIRef = 6'h20 (6'b100000)
        ini_mem[8'h11] = 8'h08; // NvTrmDacEa
        
        // System Settings
        ini_mem[8'h01] = 8'h03; // POK_OV_SEL / HYS
        ini_mem[8'h02] = 8'h45; // SYSMON_VSEL / SYSWARN_VSEL
        ini_mem[8'h03] = 8'h1D; // EnOsc, PwrBckPgDgliTime, etc. (t_EnOSC_Digi = 1)
        ini_mem[8'h04] = 8'h15;
        ini_mem[8'h05] = 8'hA5;
        ini_mem[8'h06] = 8'h07;
        
        // Target CDAC values for soft start ramping (Reg 8'h60 - 8'h65)
        ini_mem[8'h60] = 8'hC0; // B1 CDAC target
        ini_mem[8'h61] = 8'hB0; // B2 CDAC target
        ini_mem[8'h62] = 8'hA0; // B3 CDAC target
        ini_mem[8'h63] = 8'h90; // B4 CDAC target
        ini_mem[8'h64] = 8'h80; // L1 CDAC target
        ini_mem[8'h65] = 8'h70; // L2 CDAC target
    end

    // Asynchronous Read Behavior
    // We assume Vdd (power supply) is active (e.g. 1'b1 or high-z / real logic)
    assign DOUT = (EFUSE_EN && !WR_EN) ? ini_mem[ADDR] : 8'h00;

    // Emulate programming (write) operation behaviorally for verification
    always @(posedge EFUSE_EN) begin
        if (WR_EN) begin
            ini_mem[ADDR] <= DIN;
            $display("[eFUSE behavioral] Programming eFUSE Addr 8'h%h with Data 8'h%h", ADDR, DIN);
        end
    end

endmodule
