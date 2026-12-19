// DESCRIPTION: Verilator: Verilog Test module
//
// This file ONLY is placed under the Creative Commons Public Domain.
// SPDX-FileCopyrightText: 2026 Jonathan Kimmitt
// SPDX-License-Identifier: CC0-1.0

// The mapped netlist of t_synth_map_assert.v against its behaviour, with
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

module LDCE #(parameter [0:0] INIT = 0) (input G, input GE, input D, input CLR, output reg Q = INIT);
  always_latch if (CLR) Q = 1'b0; else if (G && GE) Q = D;
endmodule
module LDPE #(parameter [0:0] INIT = 1) (input G, input GE, input D, input PRE, output reg Q = INIT);
  always_latch if (PRE) Q = 1'b1; else if (G && GE) Q = D;
endmodule

`define TOP ref_t
`define UNIQUE
`define UNIQUE0
`define PRIORITY
`include "t/t_synth_map_assert.v"

module tb;
  logic clk = 0, rst_n = 1, a = 0, b = 0, c = 0;
  logic [1:0] s = 0;
  wire q_unique_m, q_unique_r;
  wire [1:0] q_unique0_m, q_unique0_r;
  wire [1:0] q_priority_m, q_priority_r;
  wire [1:0] q_hold_m, q_hold_r;
  wire [1:0] q_latch_m, q_latch_r;
  wire q_ff_m, q_ff_r;
  wire [1:0] q_case_m, q_case_r;
  t dut(.clk(clk), .rst_n(rst_n), .a(a), .b(b), .c(c), .s(s),
    .q_unique(q_unique_m),
    .q_unique0(q_unique0_m),
    .q_priority(q_priority_m),
    .q_hold(q_hold_m),
    .q_latch(q_latch_m),
    .q_ff(q_ff_m),
    .q_case(q_case_m));
  ref_t refm(.clk(clk), .rst_n(rst_n), .a(a), .b(b), .c(c), .s(s),
    .q_unique(q_unique_r),
    .q_unique0(q_unique0_r),
    .q_priority(q_priority_r),
    .q_hold(q_hold_r),
    .q_latch(q_latch_r),
    .q_ff(q_ff_r),
    .q_case(q_case_r));
  task check;
    if (q_unique_m !== q_unique_r) begin
      $write("%%Error: %0t: q_unique netlist %h source %h\n", $time, q_unique_m, q_unique_r);
      $stop;
    end
    if (q_unique0_m !== q_unique0_r) begin
      $write("%%Error: %0t: q_unique0 netlist %h source %h\n", $time, q_unique0_m, q_unique0_r);
      $stop;
    end
    if (q_priority_m !== q_priority_r) begin
      $write("%%Error: %0t: q_priority netlist %h source %h\n", $time, q_priority_m, q_priority_r);
      $stop;
    end
    if (q_hold_m !== q_hold_r) begin
      $write("%%Error: %0t: q_hold netlist %h source %h\n", $time, q_hold_m, q_hold_r);
      $stop;
    end
    if (q_latch_m !== q_latch_r) begin
      $write("%%Error: %0t: q_latch netlist %h source %h\n", $time, q_latch_m, q_latch_r);
      $stop;
    end
    if (q_case_m !== q_case_r) begin
      $write("%%Error: %0t: q_case netlist %h source %h\n", $time, q_case_m, q_case_r);
      $stop;
    end
    if (q_ff_m !== q_ff_r) begin
      $write("%%Error: %0t: q_ff netlist %h source %h\n", $time, q_ff_m, q_ff_r);
      $stop;
    end
  endtask
  initial begin
    #1 rst_n = 0;
    #1 rst_n = 1;
    #1 check;
    for (int i = 0; i < 2000; ++i) begin
      #1 clk = 1;
      #1 check;
      clk = 0;
      {a, b, c} = 3'($urandom);
      #1 s = 2'($urandom);
      #1 check;
    end
    $write("*-* All Finished *-*\n");
    $finish;
  end
endmodule
