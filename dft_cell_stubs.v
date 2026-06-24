// =============================================================================
// File Name   : dft_cell_stubs.v
// Description : Behavioral stubs for Cadence PDK DFT primitives.
//               Used for LOCAL iverilog simulation ONLY.
//               On the Cadence workstation, the real PDK cells are used.
// =============================================================================

// mybuf: Single-input buffer
module mybuf (
    input  wire in,
    output wire out
);
    assign out = in;
endmodule

// mymux: 2-to-1 multiplexer
//   sel=0 -> out=in0
//   sel=1 -> out=in1
module mymux (
    input  wire in0,
    input  wire in1,
    input  wire sel,
    output wire out
);
    assign out = sel ? in1 : in0;
endmodule
