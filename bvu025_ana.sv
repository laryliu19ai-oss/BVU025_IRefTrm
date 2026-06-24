// =============================================================================
// File Name   : bvu025_ana.sv
// Block Name  : BVU025_ANA (Simple Behavioral Analog Block)
// Description : Models the analog front-end for I2C SCL/SDA pads, the 3-stage
//               inverter chain for SDA pull-down, and the analog comparator
//               for SAR trim of NvTrmIRef.
// =============================================================================

`timescale 1ns/1ps

module BVU025_ANA #(
    parameter [5:0] TARGET_TRIM_CODE = 6'h1A // Target code is 6'h1A (26 decimal)
)(
    // Pad Interface (connected to physical testbench / package pins)
    input  wire SCL_pad,
    inout  wire SDA_pad,

    // Power and Control inputs
    input  real VIN,
    input  wire RgTestMode,
    input  wire [3:0] RgTestStep,
    input  wire [2:0] RgBlkSel,

    // Digital Core Interface (from/to BVU025_DIG_TOP)
    output wire ck_SCL_IN,
    output wire ck_SDA_IN,
    input  wire ck_SDA_OUT, // Active-low SDAO from digital core
    
    // Trim and Comparator Interface
    input  wire [5:0] NvTrmIRef,
    output wire d_SAR_SIG // Comparator feedback to digital core
);

    // =========================================================================
    // 1. I2C SCL and SDA Buffers
    // =========================================================================
    // SCL and SDA signals are buffered and sent to the digital block
    assign ck_SCL_IN = SCL_pad;
    assign ck_SDA_IN = SDA_pad;

    // =========================================================================
    // 2. I2C SDA Pull-Down Driver (3-stage Inverter Chain to NMOS SDA_PL)
    // =========================================================================
    // SDAO/ck_SDA_OUT from digital core goes through 3 inverters in ANA
    wire inv1 = ~ck_SDA_OUT;
    wire inv2 = ~inv1;
    wire inv3 = ~inv2; // Net driving the gate of SDA_PL NMOS (equivalent to ~ck_SDA_OUT)

    // When inv3 is High (ck_SDA_OUT is Low/0), the NMOS turns on and pulls down SDA pad.
    // When inv3 is Low (ck_SDA_OUT is High/1), the NMOS turns off and releases SDA pad.
    assign SDA_pad = (inv3 === 1'b1) ? 1'b0 : 1'bz;

    // =========================================================================
    // 3. Analog Comparator for SAR Trim (d_SAR_SIG)
    // =========================================================================
    reg d_SAR_SIG_reg;
    real iref_internal;
    real iref_external;

    always @(*) begin
        // Internal bias current modeled using NvTrmIRef: 1.0uA base + 38.46uA step size
        iref_internal = 1.0e-6 + NvTrmIRef * 3.85e-8;
        // External target bias current sourced for comparison (2.02uA)
        iref_external = 2.02e-6;
    end

    always @(*) begin
        // The comparator is active when VIN is above UVLO threshold (e.g. 2.7V)
        // and Test Mode is enabled with Block 0, Step E.
        if (VIN >= 2.7 && RgTestMode && (RgBlkSel == 3'h0) && (RgTestStep == 4'hE)) begin
            // Analog comparator: outputs 1 if internal current exceeds external target
            d_SAR_SIG_reg = (iref_internal > iref_external);
        end else begin
            d_SAR_SIG_reg = 1'b0;
        end
    end

    // Add a realistic analog settling time (e.g., 200ns) using a transport delay
    // to visualize the comparison transition cleanly in the waveform.
    assign #200 d_SAR_SIG = d_SAR_SIG_reg;

endmodule
