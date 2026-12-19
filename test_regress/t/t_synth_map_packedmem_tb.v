// DESCRIPTION: Verilator: Verilog Test module
//
// This file ONLY is placed under the Creative Commons Public Domain.
// SPDX-FileCopyrightText: 2026 Jonathan Kimmitt
// SPDX-License-Identifier: CC0-1.0

// The mapped netlist of t_synth_map_packedmem.v against its behaviour, with
// models of the cells it is made of

module LUT1 #(parameter [1:0] INIT = 0) (input I0, output O);
  assign O = INIT[I0];
endmodule
module LUT2 #(parameter [3:0] INIT = 0) (input I0, input I1, output O);
  assign O = INIT[{I1, I0}];
endmodule
module LUT3 #(parameter [7:0] INIT = 0) (input I0, input I1, input I2, output O);
  assign O = INIT[{I2, I1, I0}];
endmodule
module LUT4 #(parameter [15:0] INIT = 0) (input I0, input I1, input I2, input I3, output O);
  assign O = INIT[{I3, I2, I1, I0}];
endmodule
module LUT5 #(parameter [31:0] INIT = 0) (input I0, input I1, input I2, input I3, input I4, output O);
  assign O = INIT[{I4, I3, I2, I1, I0}];
endmodule
module LUT6 #(parameter [63:0] INIT = 0)
  (input I0, input I1, input I2, input I3, input I4, input I5, output O);
  assign O = INIT[{I5, I4, I3, I2, I1, I0}];
endmodule
module FDRE #(parameter [0:0] INIT = 0) (input C, input CE, input D, input R, output reg Q = INIT);
  always @(posedge C) if (R) Q <= 1'b0; else if (CE) Q <= D;
endmodule
module FDSE #(parameter [0:0] INIT = 1) (input C, input CE, input D, input S, output reg Q = INIT);
  always @(posedge C) if (S) Q <= 1'b1; else if (CE) Q <= D;
endmodule

module FDCE #(parameter [0:0] INIT = 0) (input C, input CE, input D, input CLR, output reg Q = INIT);
  always @(posedge C or posedge CLR) if (CLR) Q <= 1'b0; else if (CE) Q <= D;
endmodule
module FDPE #(parameter [0:0] INIT = 1) (input C, input CE, input D, input PRE, output reg Q = INIT);
  always @(posedge C or posedge PRE) if (PRE) Q <= 1'b1; else if (CE) Q <= D;
endmodule
module MUXF7(input I0, input I1, input S, output O);
  assign O = S ? I1 : I0;
endmodule
module MUXF8(input I0, input I1, input S, output O);
  assign O = S ? I1 : I0;
endmodule
module CARRY4(input CI, input CYINIT, input [3:0] DI, input [3:0] S, output reg [3:0] CO,
              output reg [3:0] O);
  always_comb begin
    reg carry;
    carry = CI | CYINIT;
    for (int i = 0; i < 4; ++i) begin
      O[i] = S[i] ^ carry;
      CO[i] = S[i] ? carry : DI[i];
      carry = CO[i];
    end
  end
endmodule
module RAM64X1D #(parameter [63:0] INIT = 0)
  (input WCLK, input WE, input D, input A0, input A1, input A2, input A3, input A4, input A5,
   input DPRA0, input DPRA1, input DPRA2, input DPRA3, input DPRA4, input DPRA5, output SPO,
   output DPO);
  reg [63:0] mem = INIT;
  assign SPO = mem[{A5, A4, A3, A2, A1, A0}];
  assign DPO = mem[{DPRA5, DPRA4, DPRA3, DPRA2, DPRA1, DPRA0}];
  always @(posedge WCLK) if (WE) mem[{A5, A4, A3, A2, A1, A0}] <= D;
endmodule

`define TOP ref_t
`include "t/t_synth_map_packedmem.v"

module tb;
  logic clk = 0, rst_n = 1, e = 0;
  logic [1:0] we = 0;
  logic [3:0][4:0] a = 0;
  logic [1:0][31:0] d = 0;
  wire [127:0] q_rf_m, q_rf_r;
  wire [63:0] q_unp_m, q_unp_r;
  wire [31:0] q_flat_m, q_flat_r;
  wire [11:0] q_odd_m, q_odd_r;
  wire [7:0] q_part_m, q_part_r;
  wire [15:0] q_sync_m, q_sync_r;
  wire [31:0] q_tdp_m, q_tdp_r;
  wire [31:0] q_deep_m, q_deep_r;
  wire [31:0] q_init_m, q_init_r;
  wire [15:0] q_low_m, q_low_r;
  wire [31:0] q_whole_m, q_whole_r;
  wire [7:0] q_const_m, q_const_r;
  wire [7:0] q_clr_m, q_clr_r;
  wire [7:0] q_dyn_m, q_dyn_r;
  t dut(.clk(clk), .rst_n(rst_n), .we(we), .a(a), .d(d), .e(e),
    .q_rf(q_rf_m),
    .q_unp(q_unp_m),
    .q_flat(q_flat_m),
    .q_odd(q_odd_m),
    .q_part(q_part_m),
    .q_sync(q_sync_m),
    .q_tdp(q_tdp_m),
    .q_deep(q_deep_m),
    .q_init(q_init_m),
    .q_low(q_low_m),
    .q_whole(q_whole_m),
    .q_const(q_const_m),
    .q_clr(q_clr_m),
    .q_dyn(q_dyn_m));
  ref_t refm(.clk(clk), .rst_n(rst_n), .we(we), .a(a), .d(d), .e(e),
    .q_rf(q_rf_r),
    .q_unp(q_unp_r),
    .q_flat(q_flat_r),
    .q_odd(q_odd_r),
    .q_part(q_part_r),
    .q_sync(q_sync_r),
    .q_tdp(q_tdp_r),
    .q_deep(q_deep_r),
    .q_init(q_init_r),
    .q_low(q_low_r),
    .q_whole(q_whole_r),
    .q_const(q_const_r),
    .q_clr(q_clr_r),
    .q_dyn(q_dyn_r));
  task check;
    if (q_rf_m !== q_rf_r) begin
      $write("%%Error: %0t: q_rf netlist %h source %h\n", $time, q_rf_m, q_rf_r);
      $stop;
    end
    if (q_unp_m !== q_unp_r) begin
      $write("%%Error: %0t: q_unp netlist %h source %h\n", $time, q_unp_m, q_unp_r);
      $stop;
    end
    if (q_flat_m !== q_flat_r) begin
      $write("%%Error: %0t: q_flat netlist %h source %h\n", $time, q_flat_m, q_flat_r);
      $stop;
    end
    if (q_odd_m !== q_odd_r) begin
      $write("%%Error: %0t: q_odd netlist %h source %h\n", $time, q_odd_m, q_odd_r);
      $stop;
    end
    if (q_part_m !== q_part_r) begin
      $write("%%Error: %0t: q_part netlist %h source %h\n", $time, q_part_m, q_part_r);
      $stop;
    end
    if (q_sync_m !== q_sync_r) begin
      $write("%%Error: %0t: q_sync netlist %h source %h\n", $time, q_sync_m, q_sync_r);
      $stop;
    end
    if (q_tdp_m !== q_tdp_r) begin
      $write("%%Error: %0t: q_tdp netlist %h source %h\n", $time, q_tdp_m, q_tdp_r);
      $stop;
    end
    if (q_deep_m !== q_deep_r) begin
      $write("%%Error: %0t: q_deep netlist %h source %h\n", $time, q_deep_m, q_deep_r);
      $stop;
    end
    if (q_init_m !== q_init_r) begin
      $write("%%Error: %0t: q_init netlist %h source %h\n", $time, q_init_m, q_init_r);
      $stop;
    end
    if (q_low_m !== q_low_r) begin
      $write("%%Error: %0t: q_low netlist %h source %h\n", $time, q_low_m, q_low_r);
      $stop;
    end
    if (q_whole_m !== q_whole_r) begin
      $write("%%Error: %0t: q_whole netlist %h source %h\n", $time, q_whole_m, q_whole_r);
      $stop;
    end
    if (q_const_m !== q_const_r) begin
      $write("%%Error: %0t: q_const netlist %h source %h\n", $time, q_const_m, q_const_r);
      $stop;
    end
    if (q_clr_m !== q_clr_r) begin
      $write("%%Error: %0t: q_clr netlist %h source %h\n", $time, q_clr_m, q_clr_r);
      $stop;
    end
    if (q_dyn_m !== q_dyn_r) begin
      $write("%%Error: %0t: q_dyn netlist %h source %h\n", $time, q_dyn_m, q_dyn_r);
      $stop;
    end
  endtask
  initial begin
    // a memory with no initial block starts at 0 in the netlist, as these do in two states;
    // the one filled by $random is 0 there
    #1;
    for (int i = 0; i < 2; ++i) for (int j = 0; j < 32; ++j) refm.rf[i][j] = 0;
    rst_n = 0;
    #1 rst_n = 1;
    #1 check;
    for (int i = 0; i < 20000; ++i) begin
      #1 clk = 1;
      #1 check;
      clk = 0;
      a = 20'($urandom);
      // the same address on two ports often
      if ($urandom_range(0, 3) == 0) a[1] = a[0];
      if ($urandom_range(0, 3) == 0) a[2] = a[0];
      if ($urandom_range(0, 3) == 0) a[3] = a[1];
      d = {$urandom, $urandom};
      we = 2'($urandom);
      e = 1'($urandom);
      #1 check;
    end
    $write("*-* All Finished *-*\n");
    $finish;
  end
endmodule
